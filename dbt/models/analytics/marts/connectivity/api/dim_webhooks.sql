-- dim_webhooks.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily']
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

    from {{ ref('stg_deel_oauth2__webhooks') }}

    where is_current_version = true

)

select * from final
