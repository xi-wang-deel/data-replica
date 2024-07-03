-- fact_looker_content_validation.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'admin',
    tags = ['daily']
) }}

with explore_owner as (
    select *
    from {{ ref('stg_google_sheets_deel__looker_explores_documentation') }}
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

        --Numerics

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
)

select *
from final
