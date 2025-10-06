-- fact_looker_explore_views.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with final as (

    select

        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['model_name', 'explore_name', 'view_name', 'view_original_name', 'view_label']) }} as pk,

        -- IDs


        -- Strings
        model_name,
        explore_name,
        view_name,
        view_original_name,
        view_label,
        view_category,
        relationship,
        sql_on,
        join_type,


        --Numerics

        --Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured Data
        filtered_fields,
        array_agg(distinct field_view_lookml_directory)[0]::string as field_view_lookml_directory,
        array_agg(distinct field_view_lookml_link)[0]::string as field_view_lookml_link,
        booland_agg(is_field_unused_last_90_days) as is_view_unused_last_90_days

    from
        {{ ref('int_looker_model_explores_views_fields') }}
    {{ dbt_utils.group_by(n=11) }}
)

select *
from final
