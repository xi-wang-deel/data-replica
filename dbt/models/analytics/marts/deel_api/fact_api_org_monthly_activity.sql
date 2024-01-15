-- fact_api_org_monthly_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_api',
    tags = ['hourly']
) }}

-- active orgs using API per month
with active_orgs_api_monthly as (

    select
        date_trunc('month', requested_at) as activity_month,
        organization_id,

        -- has at least one write activity
        count(iff(method = 'post', request_id, null)) >= 1
        or count(iff(method = 'patch', request_id, null)) >= 1
        or count(iff(method = 'delete', request_id, null)) >= 1
        or count(iff(method = 'put', request_id, null)) >= 1
        -- or has >= 4 get activity
        or count(iff(method = 'get', request_id, null)) >= 4 as is_org_actively_using_api

    from {{ ref('int_datadog_external_api_logs') }}
    where
        is_success = true
        and resource != 'engage'
        and method in ('post', 'patch', 'delete', 'put', 'get')
    group by 1, 2

),

all_months as (

    select distinct date_trunc('month', date) as activity_month
    from {{ ref('dim_date') }}
    where
        date between '2022-11-04' -- minimum created_at of webhooks
        and current_date()

),

-- active orgs subscribed to a webhook per month
active_orgs_webhooks_monthly as (

    select
        all_months.activity_month,
        webhooks.organization_id,
        true as is_org_subscribed_to_webhook
    from all_months
        left join {{ ref('stg_deel_oauth2__webhooks') }} as webhooks
            on
                all_months.activity_month >= date_trunc('month', webhooks.created_at)  -- all months after creation month
                and all_months.activity_month <= coalesce(date_trunc('month', webhooks.deleted_at), date_trunc('month', current_date))  -- before deleted month

    where webhooks.status = 'enabled'
    group by 1, 2

),

combined_activity as (

    select
        coalesce(api.organization_id::varchar, webhook.organization_id::varchar) as organization_id,
        coalesce(api.activity_month, webhook.activity_month) as activity_month,
        coalesce(api.is_org_actively_using_api, false) as is_org_actively_using_api,
        coalesce(webhook.is_org_subscribed_to_webhook, false) as is_org_subscribed_to_webhook
    from active_orgs_api_monthly as api
        full join active_orgs_webhooks_monthly as webhook  -- orgs that meet either condition
            on
                api.activity_month = webhook.activity_month
                and api.organization_id = webhook.organization_id

)

select * from combined_activity
