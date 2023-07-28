-- vitally_entities.sql

{{
  config(
    materialized = 'table',
    schema = 'success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['hourly']
  )
}}

with vitally_projects as (
    select *
    from {{ ref('int_vitally_projects') }}
),

final as (
    select
        -- IDs
        p.project_id as proj_id,
        p.entity_id as proj_entity_id,
        p.owner_id as proj_owner_id,
        p.project_category_id as proj_category_id,

        -- Strings
        p.owner_email as proj_owner_email,
        p.project_name as proj_name,
        p.project_status as proj_status,
        p.project_category as proj_category,
        p.country_name as proj_country_name,
        p.country_code as proj_country_code,
        p.vitally_link as proj_vitally_link,

        -- Numerics
        p.employees_onboarded as proj_employees_onboarded,
        p.days_to_go_live as proj_days_to_go_live,
        p.days_to_onboard as proj_days_to_onboard,
        p.months_since_pgl as proj_months_since_pgl,


        -- Booleans
        p.is_project_completed,
        p.is_project_planned,
        p.is_project_go_live,
        p.is_project_go_live_by_pgl,
        p.is_project_abandoned,
        p.is_project_active,

        -- Dates
        p.planned_go_live_date as proj_planned_go_live_date,
        p.actual_go_live_date as proj_actual_go_live_date,
        p.actual_completion_date as proj_actual_completion_date,

        -- Timestamps
        p.created_at as proj_created_at

    from vitally_projects as p
)

select *
from final
