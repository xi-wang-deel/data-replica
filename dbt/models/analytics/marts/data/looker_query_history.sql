-- looker_query_history.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily'],
    on_schema_change = 'append_new_columns'
) }}

with final as (

    select

        -- Primary Key
        looker_history_id,

        -- IDs
        snowflake_query_id,
        looker_history_slug,
        looker_query_id,
        looker_user_id,
        looker_dashboard_id,

        -- Strings
        looker_dashboard_url,
        looker_history_status,
        looker_history_result_source,
        looker_explore,
        looker_user_name,
        snowflake_user_name,
        user_email,
        looker_dashboard_title,
        query_text,

        -- Dates
        looker_history_created_date,

        -- Timestamps
        query_start_time,
        extracted_from_looker_at,

        -- Semi-structured Data
        looker_query_fields

    from {{ ref('int_looker_query_history') }}
    {% if is_incremental() %}
        where extracted_from_looker_at > (select max(extracted_from_looker_at) from {{ this }}) --noqa
    {% endif %}
)

select *
from final
