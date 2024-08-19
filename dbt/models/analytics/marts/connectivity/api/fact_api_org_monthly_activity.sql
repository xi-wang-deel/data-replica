-- fact_api_org_monthly_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_api',
    tags = ['bi_daily']
) }}


with active_orgs_monthly as (

    select distinct
        organization_id,
        reporting_month as activity_month
    from {{ ref('int_organization_contracts_monthly') }}
    where
        contracts_active_monthly > 0
        and (organization_id is not null and organization_id != 'no_organization_attributed')

),

-- active orgs using API per month
active_orgs_api_monthly as (

    select distinct
        date_trunc('month', activity_date) as activity_month,
        organization_id,
        request_type,
        is_org_monthly_active as is_org_actively_using_api,
        is_org_monthly_using_gp_endpoint as is_org_monthly_using_gp_endpoint

    from {{ ref('fact_api_org_daily_activity') }}
    where
        is_org_monthly_active = true
        or is_org_monthly_using_gp_endpoint = true

),

all_months as (

    select distinct first_day_of_month as activity_month
    from {{ ref('dim_date') }}
    where
        date between '2022-11-04' -- minimum created_at of webhooks
        and current_date()

),

enabled_webhooks as (

    select
        organization_id,
        webhook_type,
        valid_from,
        valid_to
    from {{ ref('stg_deel_oauth2__webhooks') }}
    where webhook_status = 'enabled'

),

-- active orgs subscribed to a webhook per month
active_orgs_webhooks_monthly as (

    select
        all_months.activity_month,
        webhooks.organization_id,
        webhooks.webhook_type as request_type,
        true as is_org_subscribed_to_webhook
    from all_months
        left join enabled_webhooks as webhooks
            on
                all_months.activity_month >= date_trunc('month', webhooks.valid_from)
                and all_months.activity_month < date_trunc('month', webhooks.valid_to)
    group by 1, 2, 3

),

api_activity as (

    select
        coalesce(api.organization_id::varchar, webhook.organization_id::varchar) as organization_id,
        coalesce(api.activity_month, webhook.activity_month)::date as activity_month,
        coalesce(api.request_type, webhook.request_type) as request_type,
        coalesce(api.is_org_actively_using_api, false) as is_org_actively_using_api,
        coalesce(webhook.is_org_subscribed_to_webhook, false) as is_org_subscribed_to_webhook,
        coalesce(api.is_org_monthly_using_gp_endpoint, false) as is_org_monthly_using_gp_endpoint
    from active_orgs_api_monthly as api
        full join active_orgs_webhooks_monthly as webhook  -- orgs that meet either condition
            on
                api.activity_month = webhook.activity_month
                and api.organization_id = webhook.organization_id
                and api.request_type = webhook.request_type

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['active_orgs_monthly.activity_month', 'active_orgs_monthly.organization_id', 
            'api_activity.request_type']) }} as pk,
        active_orgs_monthly.organization_id,
        api_activity.request_type,
        iff(api_activity.is_org_actively_using_api = true or api_activity.is_org_subscribed_to_webhook = true, true, false)
            as has_active_api_usage,
        api_activity.is_org_actively_using_api,
        api_activity.is_org_subscribed_to_webhook,
        api_activity.is_org_monthly_using_gp_endpoint,
        active_orgs_monthly.activity_month,
        min(api_activity.activity_month) over (partition by api_activity.organization_id) as first_active_month,
        max(api_activity.activity_month) over (partition by api_activity.organization_id) as last_active_month
    from active_orgs_monthly
        left join api_activity  /* left joining to get all orgs with active contract as the denominator of adoption metric,
                                   will be changed when required upstream models are created */
            on
                active_orgs_monthly.organization_id = api_activity.organization_id
                and active_orgs_monthly.activity_month = api_activity.activity_month

)

select * from final
