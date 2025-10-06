-- fact_webhook_events.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    incremental_strategy='delete+insert',
    unique_key=['unique_key'],
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['daily']
) }}


with final as (

    select
        events.unique_key,
        events.event_id,
        events.organization_id,

        event_types.event_name,
        event_types.event_module_label,

        events.event_created_at,
        events.event_updated_at,
        {{ dbt.current_timestamp() }} as dbt_processed_at

    from {{ ref('int_webhook_events_unioned') }} as events
        left join {{ ref('stg_deel_integrations__oauth2_event_types') }} as event_types
            on events.event_type_id = event_types.event_type_id

    {% if is_incremental() %}
        where events.event_updated_at >= (select max(event_updated_at)::date from {{ this }})
    {% endif %}

)

select * from final
