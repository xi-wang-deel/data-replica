-- rpt_vitally_projects_global_payroll.sql

{{
  config(
    materialized = 'table',
    schema = 'success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['hourly']
  )
}}

-- Todo: add csat join

with final as (
    select
        p.project_id,
        p.organization_id,
        p.entity_id,
        p.owner_id,
        p.project_category_id,
        p.project_status_id,
        p.vitally_link,

        -- Strings
        p.owner_email,
        p.project_name,
        p.project_status,
        p.project_category,
        p.country_name,
        p.country_code,

        -- Numerics
        p.employees_onboarded,
        p.days_to_go_live,
        p.days_to_onboard,
        p.months_since_pgl,

        -- Booleans
        p.is_project_completed,
        p.is_project_planned,
        p.is_project_go_live,
        p.is_project_go_live_by_pgl,
        p.is_project_abandoned,
        p.is_project_active,

        -- Dates
        p.planned_go_live_date,
        p.actual_go_live_date,
        p.actual_completion_date,

        -- Timestamps
        p.created_at
    from {{ ref('int_vitally_projects') }} as p
    where project_category_id = 'cbdddb48-6774-438f-b6a6-a3256d815e0d'
)

select *
from final
