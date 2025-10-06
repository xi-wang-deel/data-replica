-- dim_webhooks.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['daily']
) }}

with final as (

    select
        webhook_id,
        organization_id,

        webhook_status,
        webhook_name,
        webhook_description,
        webhook_url,
        webhook_events,
        webhook_type,
        api_version,

        is_internal,
        is_hidden,
        is_deleted,

        created_at,
        updated_at

    from {{ ref('int_webhooks_unioned') }}

    where is_current_version = true

)

select * from final
