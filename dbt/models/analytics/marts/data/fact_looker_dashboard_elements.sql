-- fact_looker_dashboard_elements.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'admin',
    tags = ['daily'],
    enabled = false
) }}

with final as (

    select

        -- Primary Key
        pk,

        -- IDs
        dashboard_id,
        dashboard_element_id,
        look_id,


        -- strings
        element_title,
        element_note_text,
        element_note_state,
        element_note_display_location

        -- Numerics

        -- dates

        -- timestamps

        -- Semi-structured Data


    from
        {{ ref('int_looker_dashboards_visuals') }}
    {{ dbt_utils.group_by(n=8) }}
)

select *
from final
