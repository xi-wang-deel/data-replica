-- fact_looker_dashboards.sql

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
        dashboard_id,
        folder_id,

        -- IDs


        -- Strings
        folder_name,
        folder_path,
        folder_category,
        folder_creator_email,
        dashboard_title,
        dashboard_description,


        --numerics
        item_view_count,
        item_favorite_count,


        --booleans
        iff(min(datediff('day', query_created_date, current_date())) > 90, false, true) as was_used_in_the_last_90_days,


        -- Dates
        max(query_created_date) as last_dashboard_query_ran_at,
        min(datediff('day', query_created_date, current_date())) as days_since_last_dashboard_query_ran


        -- Timestamps

        -- Semi-structured Data

    from
        {{ ref('int_looker_dashboards_visuals') }}
    {{ dbt_utils.group_by(n=10) }}
)

select *
from final
