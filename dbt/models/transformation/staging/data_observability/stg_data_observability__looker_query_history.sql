-- stg_data_observability__looker_query_history.sql

{{ config(
    materialized = 'view',
    schema = 'data_team',
    tags = ['hourly']
) }}

with final as (
    select

        -- Primary Key
        history_id as looker_history_id,

        -- IDs
        history_slug,
        query_id,
        query_slug,
        user_id,
        dashboard_id_user_defined_only,

        -- Strings
        history_status,
        history_result_source,
        query_explore,
        query_model,
        user_name,
        user_email,
        dashboard_title,

        -- Dates
        history_created_date,

        -- Timestamps
        inserted_at,

        -- Semi-structured Data
        try_parse_json(query_fields)::array as query_fields,
        try_parse_json(query_filters)::array as query_filters,
        try_parse_json(query_pivots_used)::array as query_pivots

    from {{ source('data_observability', 'looker_history') }}
    qualify row_number() over (partition by looker_history_id order by inserted_at desc) = 1
)

select *
from final
