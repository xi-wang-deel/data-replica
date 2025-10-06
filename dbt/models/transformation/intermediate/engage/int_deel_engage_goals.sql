-- int_deel_engage_goals

{{ config(
    materialized = 'table',
    schema = 'engage',
    tags = ['daily', 'engage']
) }}

with base as (
    select
        goal_id,
        organization_id,
        created_by_hris_organization_user_id,
        visibility_slug,
        goal_type_slug,
        approved_by_hris_organization_user_id,
        rejected_by_hris_organization_user_id,
        marked_as_pending_by_hris_organization_user_id,
        title as goal_title,
        path as goal_path,
        should_sub_goals_inherit_visibility,
        richtext_description,
        is_progress_tracking_disabled,
        goal_status_id,
        starts_at,
        due_at,
        created_at,
        updated_at,
        approved_at,
        rejected_at,
        marked_as_pending_at
    from {{ ref('stg_deel_hr_suite__goals') }}
    where deleted_at is null -- remove deleted goals 

),

approved_or_rejected as (
    select
        goal_id,
        max(approved_at) as max_approved_at,
        max(rejected_at) as max_rejected_at
    from base
    group by 1

),

goal_progresses as (
    select
        goal_id,
        value,
        normalized_value_percentage
    from {{ ref('stg_deel_hr_suite__goal_progresses') }}
    qualify row_number() over (partition by goal_id order by updated_at desc) = 1 ----get the latest values

),

goal_cycles as (

    select
        gcg.goal_id,
        gc.title,
        gc.created_at,
        gc.updated_at
    from {{ ref('stg_deel_hr_suite__goal_cycles') }} as gc
        inner join {{ ref('stg_deel_hr_suite__goal_cycle_goals') }} as gcg
            on gc.goal_cycle_id = gcg.goal_cycle_id
    qualify row_number() over (partition by gcg.goal_id order by gc.updated_at desc) = 1 -- getting the latest goal cycle title for each goal

),

goal_status as (

    select
        unique_key,
        goal_id,
        goal_status,
        status_created_at,
        status_updated_at
    from {{ ref('int_deel_engage_goal_statuses') }}
    qualify row_number() over (partition by goal_id order by status_updated_at desc) = 1

),

final as (
    select
        b.goal_id,
        b.organization_id,
        b.created_by_hris_organization_user_id,
        b.visibility_slug,
        b.goal_type_slug,
        b.approved_by_hris_organization_user_id,
        b.rejected_by_hris_organization_user_id,
        b.marked_as_pending_by_hris_organization_user_id,
        b.goal_title,
        b.goal_path,
        b.richtext_description,
        b.is_progress_tracking_disabled,
        b.goal_status_id,
        b.should_sub_goals_inherit_visibility,
        b.starts_at,
        b.due_at,
        b.created_at,
        b.approved_at,
        b.rejected_at,
        b.marked_as_pending_at,
        gc.title as goal_cycle_title,
        gc.created_at as goal_cycle_created_at,
        gc.updated_at as goal_cycle_updated_at,
        g.status_updated_at as latest_updated_at,
        coalesce(g.goal_status, 'no status') as latest_goal_status,
        gp.value,
        gp.normalized_value_percentage,
        case
            when a.max_approved_at > a.max_rejected_at then 'approved'
            when a.max_approved_at is not null and a.max_rejected_at is null then 'approved'
            when a.max_rejected_at > a.max_approved_at then 'rejected'
            when a.max_rejected_at is not null and a.max_approved_at is null then 'rejected'
            when a.max_approved_at is null and a.max_rejected_at is null then 'awaiting decision'
        end as goal_approval_status
    from base as b
        left join goal_status as g
            on b.goal_id = g.goal_id
        left join approved_or_rejected as a
            on b.goal_id = a.goal_id
        left join goal_cycles as gc
            on b.goal_id = gc.goal_id
        left join goal_progresses as gp
            on b.goal_id = gp.goal_id

)

select * from final
