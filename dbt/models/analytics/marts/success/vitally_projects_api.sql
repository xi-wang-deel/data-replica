-- vitally_projects_api.sql

{{
  config(
    materialized = 'table',
    schema = 'success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'project_id',
    tags = ['hourly']
  )
}}

with projects as (
    select *
    from {{ ref('stg_vitally_deel__projects') }}
),

country_data as (
    select
        name,
        alpha_2
    from {{ ref('countries') }}
),

admins as (
    select *
    from {{ ref('stg_vitally_deel__admins') }}
),

final as (
    select
        p.project_id,
        p.organization_id,
        p.project_entity_id,
        p.project_owner_id,
        p.project_category_id,
        p.project_status_id,
        p.project_vitally_link,

        -- Strings
        a.email as project_owner_email,
        p.project_name,
        p.project_status,
        p.project_category_name,
        p.project_country_name,
        c.alpha_2 as project_country_code,

        -- Numerics
        p.duration_in_days,
        p.employees_onboarded,
        datediff(day, p.project_created_at, p.actual_go_live_date) as days_to_go_live,
        datediff(day, p.project_created_at, p.actual_completion_date) as days_to_onboard,
        datediff(month, p.planned_go_live_date, current_date) as months_since_pgl,

        -- Booleans
        p.is_project_completed,
        p.is_project_planned,
        p.is_project_go_live,
        p.is_project_go_live_by_pgl,
        p.is_project_abandoned,
        p.is_project_active,

        -- Dates
        p.target_start_date,
        p.actual_start_date,
        p.actual_completion_date,
        p.target_completion_date,
        p.planned_go_live_date,
        p.actual_go_live_date,

        -- Timestamps
        p.project_created_at
    from
        projects as p
        left join admins as a
            on p.project_owner_id = a.user_id
        left join country_data as c
            on p.project_country_name = c.name
)

select *
from final
