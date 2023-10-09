-- vitally_projects_api.sql

{{
  config(
    materialized = 'table',
    schema = 'success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'project_id',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
  )
}}

with projects as (
    select *
    from {{ ref('stg_vitally_deel__projects') }}
),

admins as (
    select
        user_id,
        email
    from {{ ref('stg_vitally_deel__admins') }}
),

country_data as (
    select
        name,
        alpha_2
    from {{ ref('countries') }}
),

final as (
    select
        p.project_id,
        p.organization_id,
        case
            when p.project_country_name is not null
                then {{ dbt_utils.surrogate_key(['p.organization_id', 'p.project_country_name']) }}
            else null
        end as project_org_country_key,
        p.project_entity_id,
        p.project_owner_id,
        p.project_category_id,
        p.project_status_id,
        p.project_vitally_link,

        -- Strings
        a.email as project_owner_email,
        p.project_name,
        p.project_status_name,
        p.project_category_name,
        p.project_country_name,
        c.alpha_2 as project_country_code,

        -- Numerics
        p.project_duration_in_days,
        p.project_employees_onboarded,
        datediff(day, p.project_created_at, p.project_actual_go_live_date) as project_days_to_go_live,
        datediff(day, p.project_created_at, p.project_actual_completion_date) as project_days_to_onboard,
        datediff(month, p.project_planned_go_live_date, current_date) as project_months_since_pgl,

        -- Booleans
        p.is_project_completed,
        p.is_project_planned_go_live_set,
        p.is_project_actual_go_live_set,
        p.is_project_actual_go_live_by_planned_go_live,
        p.is_project_abandoned,
        p.is_project_active,

        -- Dates
        p.project_target_start_date,
        p.project_actual_start_date,
        p.project_actual_completion_date,
        p.project_target_completion_date,
        p.project_planned_go_live_date,
        p.project_actual_go_live_date,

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
