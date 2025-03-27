-- int_deel_engage_assignments

{{ config(
    materialized = 'table',
    schema = 'engage',
    tags = ['daily', 'engage']
) }}

with organization_users as (
    select
        hris_organization_user_id,
        user_id,
        hris_profile_id,
        organization_id
    from {{ ref('stg_deel_public__hris_organization_users') }}
),

goals as (
    select
        a.assignable_id::varchar as assignment_id, -- goal_id
        null as supplementary_assignment_id,
        a.created_at,
        a.updated_at,
        o.hris_organization_user_id,
        a.organization_id,
        'goal' as assignment_type
    from {{ ref('stg_deel_hr_suite__assignments') }} as a
        inner join organization_users as o
            on a.assignee_hris_organization_user_id = o.hris_organization_user_id
    where a.assignable_type = 'goal'
    -- filtering out duplicates
    qualify
        row_number()
            over (partition by a.assignable_id, o.hris_organization_user_id, a.created_at order by a.created_at desc)
        = 1
),

journeys as (
    select
        a.assignable_id::varchar as assignment_id, -- journey_id
        null as supplementary_assignment_id,
        a.created_at,
        a.updated_at,
        o.hris_organization_user_id,
        a.organization_id,
        'journey' as assignment_type
    from {{ ref('stg_deel_hr_suite__assignments') }} as a
        inner join organization_users as o
            on a.assignee_hris_organization_user_id = o.hris_organization_user_id
    where a.assignable_type = 'journey'
    -- filtering out duplicates
    qualify
        row_number()
            over (partition by a.assignable_id, o.hris_organization_user_id, a.created_at order by a.created_at desc)
        = 1
),

careers as (
    select
        role_card_levels.role_card_id::varchar as assignment_id,
        role_card_levels.role_card_level_id as supplementary_assignment_id,
        role_card_levels.created_at,
        role_card_levels.updated_at,
        organization_users.hris_organization_user_id,
        organization_users.organization_id,
        'career' as assignment_type
    from {{ ref('stg_deel_hr_suite__hris_organization_user_role_card_levels') }} as role_card_levels
        inner join organization_users
            on role_card_levels.hris_organization_user_id = organization_users.hris_organization_user_id
),

reviews as (
    select
        a.assignable_id as assignment_id, -- reviews
        null as supplementary_assignment_id,
        a.created_at,
        a.updated_at,
        o.hris_organization_user_id,
        a.organization_id,
        'review' as assignment_type
    from {{ ref('stg_deel_hr_suite__assignments') }} as a
        inner join organization_users as o
            on a.assignee_hris_organization_user_id = o.hris_organization_user_id
    where a.assignable_type = 'reviewcycle'
    qualify
        row_number()
            over (partition by a.assignable_id, o.hris_organization_user_id, a.created_at order by a.created_at desc)
        = 1
),

surveys as (
    select
        a.assignable_id as assignment_id, -- reviews
        null as supplementary_assignment_id,
        a.created_at,
        a.updated_at,
        o.hris_organization_user_id,
        a.organization_id,
        'survey' as assignment_type
    from {{ ref('stg_deel_hr_suite__assignments') }} as a
        inner join organization_users as o
            on a.assignee_hris_organization_user_id = o.hris_organization_user_id
    where a.assignable_type = 'survey'
    qualify
        row_number()
            over (partition by a.assignable_id, o.hris_organization_user_id, a.created_at order by a.created_at desc)
        = 1
),

union_cte as (
    select * from goals
    union all
    select * from journeys
    union all
    select * from careers
    union all
    select * from reviews
    union all
    select * from surveys

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['assignment_id', 'hris_organization_user_id', 'created_at']) }} as unique_key,
        assignment_id,
        supplementary_assignment_id,
        created_at,
        updated_at,
        hris_organization_user_id,
        organization_id,
        assignment_type
    from union_cte
)

select * from final
