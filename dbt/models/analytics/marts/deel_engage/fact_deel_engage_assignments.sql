-- fact_deel_engage_assignments

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

with company_users as (
    select
        company_user_id,
        user_id,
        company_id
    from {{ ref('stg_deel_engage__company_users') }}
),

assignments as (
    select
        assignable_id,
        created_at,
        updated_at,
        company_user_id,
        assignable_type
    from {{ ref('stg_deel_engage__assignments') }}
),

goals as (
    select
        assignments.assignable_id::varchar as assignment_id, -- goal_id
        null as supplementary_assignment_id,
        assignments.created_at,
        assignments.updated_at,
        company_users.company_user_id::varchar as company_user_id,
        company_users.user_id::varchar as user_id,
        company_users.company_id,
        null as organization_id,
        'goal' as assignment_type
    from assignments
        inner join company_users
            on assignments.company_user_id = company_users.company_user_id
    where assignments.assignable_type = 'Goal'
),

journeys as (
    select
        assignments.assignable_id::varchar as assignment_id, -- journey_id
        null as supplementary_assignment_id,
        assignments.created_at,
        assignments.updated_at,
        company_users.company_user_id::varchar as company_user_id,
        company_users.user_id::varchar as user_id,
        company_users.company_id,
        null as organization_id,
        'journey' as assignment_type
    from assignments
        inner join company_users
            on assignments.company_user_id = company_users.company_user_id
    where assignments.assignable_type = 'Journey'
    -- filtering out duplicates
    qualify
        row_number()
            over (partition by assignments.assignable_id, company_users.company_user_id, assignments.created_at order by assignments.created_at desc)
        = 1
),

careers as (
    select
        role_card_levels.role_card_id::varchar as assignment_id,
        role_card_levels.role_card_level_id as supplementary_assignment_id,
        role_card_levels.created_at,
        role_card_levels.updated_at,
        company_users.company_user_id::varchar as company_user_id,
        company_users.user_id::varchar as user_id,
        company_users.company_id,
        null as organization_id,
        'career' as assignment_type
    from {{ ref('stg_deel_engage__company_user_role_card_levels') }} as role_card_levels
        inner join company_users
            on role_card_levels.company_user_id = company_users.company_user_id
),

reviews as (
    select
        fccu.feedback_cycle_id::varchar as assignment_id,
        fccu.feedback_cycle_company_user_id as supplementary_assignment_id,
        fccu.created_at,
        fccu.updated_at,
        company_users.company_user_id::varchar as company_user_id,
        company_users.user_id::varchar as user_id,
        company_users.company_id,
        null as organization_id,
        'review' as assignment_type
    from {{ ref('stg_deel_engage__feedback_cycle_company_users') }} as fccu
        inner join company_users
            on fccu.company_user_id = company_users.company_user_id
),

surveys as (
    select
        assignable_id as assignment_id,
        null as supplementary_assignment_id,
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        assignee_hris_organization_user_id::varchar as company_user_id,
        null as user_id,
        null as company_id,
        organization_id,
        'survey' as assignment_type
    from {{ ref('stg_deel_hr_suite__assignments') }}
    where assignable_type = 'survey'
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
        {{ dbt_utils.generate_surrogate_key(['assignment_id', 'company_user_id', 'created_at']) }} as unique_key,
        assignment_id,
        supplementary_assignment_id,
        created_at,
        updated_at,
        company_user_id,
        user_id,
        company_id,
        organization_id,
        assignment_type
    from union_cte
)

select * from final
