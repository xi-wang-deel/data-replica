-- fact_api_org_monthly_activity.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily']
) }}

with final as (

    select
        unique_key as pk,
        organization_id,
        request_type,
        has_active_api_usage,
        is_org_actively_using_api,
        is_org_subscribed_to_webhook,
        is_org_monthly_using_gp_endpoint,
        reporting_month as activity_month,
        first_active_month,
        last_active_month
    from {{ ref('int_organization_api_monthly') }}

)

select *
from final
