-- int_vitally_projects.sql

{{
  config(
    materialized = 'table',
    schema = 'success',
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
        p.entity_id,
        p.owner_id,
        p.project_category_id,
        p.project_status_id,
        p.vitally_link,

        -- Strings
        a.email as owner_email,
        p.project_name,
        p.project_status,
        p.project_category,
        p.country_name,
        c.alpha_2 as country_code,

        -- Numerics
        p.duration_in_days,
        p.employees_onboarded,
        datediff(day, p.created_at, p.actual_go_live_date) as days_to_go_live,
        datediff(day, p.created_at, p.actual_completion_date) as days_to_onboard,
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
        p.created_at
    from
        projects as p
        left join admins as a
            on p.owner_id = a.user_id
        left join country_data as c
            on p.country_name = c.name
)

select *
from final
