-- fact_api_org_monthly_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_api',
    tags = ['daily']
) }}

-- active orgs using API per month
with active_orgs_api_monthly as (

    select distinct
        date_trunc('month', activity_date) as activity_month,
        organization_id,
        is_org_monthly_active as is_org_actively_using_api

    from {{ ref('fact_api_org_daily_activity') }}

),

active_gp_orgs_api_monthly as (

    select distinct
        date_trunc('month', activity_date) as activity_month,
        organization_id,
        is_org_monthly_gp_active as is_org_actively_using_gp_api

    from {{ ref('fact_api_org_daily_activity') }}
    where is_org_monthly_gp_active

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
        coalesce(webhook.is_org_subscribed_to_webhook, false) as is_org_subscribed_to_webhook,
        coalesce(gp_api.is_org_actively_using_gp_api, false) as is_org_actively_using_gp_api
    from active_orgs_api_monthly as api
        full join active_orgs_webhooks_monthly as webhook  -- orgs that meet either condition
            on
                api.activity_month = webhook.activity_month
                and api.organization_id = webhook.organization_id
        left join active_gp_orgs_api_monthly as gp_api
            on
                api.activity_month = gp_api.activity_month
                and api.organization_id = gp_api.organization_id
)

select * from combined_activity
