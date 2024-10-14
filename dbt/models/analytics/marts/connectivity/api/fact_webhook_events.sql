-- fact_webhook_events.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    incremental_strategy='delete+insert',
    unique_key=['event_id'],
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily']
) }}


with final as (

    select
        events.event_id,
        events.organization_id,

        event_types.event_name,
        event_types.event_module_label,
        events.is_deleted,

        events.event_created_at,
        events.event_updated_at,
        {{ dbt.current_timestamp() }} as dbt_processed_at

    from {{ ref('stg_deel_oauth2__events') }} as events
        left join {{ ref('stg_deel_oauth2__event_types') }} as event_types
            on events.event_type_id = event_types.event_type_id

    {% if is_incremental() %}
        where events.event_updated_at >= (select max(event_updated_at)::date from {{ this }})
    {% endif %}

)

select * from final
