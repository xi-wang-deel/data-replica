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

vitally_objects as (
    select *
    from {{ ref('int_vitally_objects') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.surrogate_key(['p.project_id', 'vo.vitally_object_id']) }} as unique_key,
        p.project_id as proj_id,
        p.entity_id as proj_entity_id,
        p.owner_id as proj_owner_id,
        p.project_category_id as proj_category_id,
        vo.vitally_object_id as obj_id,
        vo.account_id as obj_account_id,
        vo.organization_id,
        vo.category_id as obj_category_id,
        vo.assignee_id as obj_assignee_id,

        -- Strings
        p.owner_email as proj_owner_email,
        p.project_name as proj_name,
        p.project_status as proj_status,
        p.project_category as proj_category,
        p.country_name as proj_country_name,
        p.country_code as proj_country_code,
        p.vitally_link as proj_vitally_link,
        vo.assignee_email as obj_assignee_email,
        vo.type as obj_type,
        vo.category_name as obj_category_name,
        vo.vitally_link as obj_vitally_link,
        vo.title as obj_title,
        vo.description as obj_description,
        vo.stage as obj_stage,
        vo.false_handoff_reason as obj_false_handoff_reason,

        -- Numerics
        p.employees_onboarded as proj_employees_onboarded,
        p.days_to_go_live as proj_days_to_go_live,
        p.days_to_onboard as proj_days_to_onboard,
        p.months_since_pgl as proj_months_since_pgl,
        vo.number_of_eors as obj_number_of_eors,


        -- Booleans
        p.is_project_completed,
        p.is_project_planned,
        p.is_project_go_live,
        p.is_project_go_live_by_pgl,
        p.is_project_abandoned,
        p.is_project_active,
        vo.is_qbr_declined as is_object_qbr_declined,

        -- Dates
        p.planned_go_live_date as proj_planned_go_live_date,
        p.actual_go_live_date as proj_actual_go_live_date,
        p.actual_completion_date as proj_actual_completion_date,
        vo.offboarding_date as obj_offboarding_date,
        vo.due_date as obj_due_date,
        vo.completed_date as obj_completed_date,

        -- Timestamps
        p.created_at as proj_created_at,
        vo.created_at as obj_created_at,
        vo.archived_at as obj_archived_at,
        vo.tags as obj_tags

    from vitally_projects as p
        full outer join vitally_objects as vo
            on p.project_id = vo.project_id
)

select *
from final
