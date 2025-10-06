-- fact_webhook_subscriptions_monthly.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['daily']
) }}

with final as (

    select
        unique_key,
        activity_month,
        webhook_id,
        organization_id,

        webhook_name,
        api_version,
        webhook_type,
        webhook_url,
        webhook_events,
        webhook_description,

        is_internal,
        is_hidden,

        created_at,
        updated_at,
        valid_from,
        valid_to

    from {{ ref('int_webhook_subscriptions_monthly') }}

)

select *
from final
