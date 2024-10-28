-- int_organization_api_monthly.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['bi_daily']
) }}


with active_orgs_monthly as (

    select distinct
        organization_id,
        reporting_month
    from {{ ref('int_organization_contracts_monthly') }}
    where
        contracts_active_monthly > 0
        and (organization_id is not null and organization_id != 'no_organization_attributed')

),

-- active orgs using API per month
active_orgs_api_monthly as (

    select
        date_trunc('month', activity_date) as activity_month,
        organization_id,
        request_type,
        is_org_monthly_active as is_org_actively_using_api,
        is_org_monthly_using_gp_endpoint as is_org_monthly_using_gp_endpoint,
        sum(count_post + count_patch + count_delete + count_put + count_get) as count_api_requests

    from {{ ref('int_api_successful_requests_daily') }}
    where is_org_monthly_active = true
    group by all

),

-- active orgs subscribed to a webhook per month
active_orgs_webhooks_monthly as (

    select
        activity_month,
        organization_id,
        webhook_type as request_type,
        true as is_org_subscribed_to_webhook,
        count(*) as count_webhook_subs
    from {{ ref('int_webhook_subscriptions_monthly') }}
    where request_type in ('direct', 'indirect')
    group by all

),

api_activity as (

    select
        coalesce(api.organization_id::varchar, webhook.organization_id::varchar) as organization_id,
        coalesce(api.activity_month, webhook.activity_month)::date as reporting_month,
        coalesce(api.request_type, webhook.request_type) as request_type,
        coalesce(api.is_org_actively_using_api, false) as is_org_actively_using_api,
        coalesce(webhook.is_org_subscribed_to_webhook, false) as is_org_subscribed_to_webhook,
        coalesce(api.is_org_monthly_using_gp_endpoint, false) as is_org_monthly_using_gp_endpoint,
        coalesce(api.count_api_requests, 0) as count_api_requests,
        coalesce(webhook.count_webhook_subs, 0) as count_webhook_subs
    from active_orgs_api_monthly as api
        full join active_orgs_webhooks_monthly as webhook  -- orgs that meet either condition
            on
                api.activity_month = webhook.activity_month
                and api.organization_id = webhook.organization_id
                and api.request_type = webhook.request_type

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['active_orgs_monthly.reporting_month', 'active_orgs_monthly.organization_id', 
            'api_activity.request_type']) }} as unique_key,
        active_orgs_monthly.organization_id,
        active_orgs_monthly.reporting_month,
        api_activity.request_type,
        iff(api_activity.is_org_actively_using_api = true or api_activity.is_org_subscribed_to_webhook = true, true, false)
            as has_active_api_usage,
        api_activity.is_org_actively_using_api,
        api_activity.is_org_subscribed_to_webhook,
        api_activity.is_org_monthly_using_gp_endpoint,
        api_activity.count_api_requests,
        api_activity.count_webhook_subs,
        min(api_activity.reporting_month) over (partition by api_activity.organization_id) as first_active_month,
        max(api_activity.reporting_month) over (partition by api_activity.organization_id) as last_active_month
    from active_orgs_monthly
        left join api_activity  /* left joining to get all orgs with active contract as the denominator of adoption metric */
            on
                active_orgs_monthly.organization_id = api_activity.organization_id
                and active_orgs_monthly.reporting_month = api_activity.reporting_month

)

select *
from final
