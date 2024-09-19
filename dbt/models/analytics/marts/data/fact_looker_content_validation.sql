-- fact_looker_content_validation.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with explore_owner as (
    select *
    from {{ ref('stg_google_sheets_deel__looker_explores_documentation') }}
),

dashboards as (
    select
        dashboard_id,
        item_view_count,
        item_favorite_count,
        max(query_created_date) as last_dashboard_query_ran_at,
        min(datediff('day', query_created_date, current_date())) as days_since_last_dashboard_query_ran
    from {{ ref('int_looker_dashboards_visuals') }}
    group by 1, 2, 3
),

looks as (
    select *
    from {{ ref('int_looker_looks') }}
),

final as (

    select

        -- Primary Key
        cv.pk,

        -- IDs


        -- Strings
        cv.message,
        cv.field_name,
        cv.element_category,
        cv.element_path,
        cv.element_title,
        cv.dashboard_title,
        cv.folder_name,
        cv.model_name,
        cv.explore_name,
        eo.team_owner,
        eo.team_owner_slack_group_id,
        eo.data_owner_email,
        eo.data_owner_slack_id,

        --Numerics
        coalesce(d.item_view_count, l.look_view_count) as element_view_count,
        coalesce(d.item_favorite_count, l.look_favorite_count) as element_favorite_count,
        coalesce(d.days_since_last_dashboard_query_ran, l.days_since_last_accessed) as days_since_last_accessed,

        --Booleans
        cv.is_removable,

        -- Dates

        -- Timestamps
        cv.content_validatation_inserted_at

        -- Semi-structured Data

    from
        {{ ref('int_looker_content_validation') }} as cv
        left join explore_owner as eo
            on
                cv.model_name = eo.explore_model
                and cv.explore_name = eo.explore_name
        left join dashboards as d
            on
                cv.dashboard_id = d.dashboard_id
                and cv.element_category = 'dashboard'
        left join looks as l
            on
                cv.look_id = l.look_id
                and cv.element_category = 'look'
)

select *
from final
