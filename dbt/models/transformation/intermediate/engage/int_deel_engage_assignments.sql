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

product_activations as (
    select distinct pa.organization_id
    from {{ ref('int_product_activations') }} as pa
    where coalesce(
        pa.is_deel_engage_career_enabled,
        pa.is_deel_engage_learning_enabled,
        pa.is_deel_engage_performance_enabled,
        pa.is_deel_engage_surveys_enabled
    ) = true
),

goals as (
    select
        a.assignment_id::varchar as assignment_id,
        null as supplementary_assignment_id,
        a.assignable_id::varchar as assignable_id,
        a.created_at,
        a.assigned_at,
        a.updated_at,
        o.hris_organization_user_id,
        a.assigned_by_hris_organization_user_id,
        a.organization_id,
        'goal' as assignment_type
    from {{ ref('stg_deel_hr_suite__assignments') }} as a
        inner join organization_users as o
            on a.assignee_hris_organization_user_id = o.hris_organization_user_id
    where a.assignable_type = 'goal'
    qualify
        row_number()
            over (partition by a.assignable_id, o.hris_organization_user_id, a.created_at order by a.created_at desc)
        = 1
),

journeys as (
    select
        a.assignment_id::varchar as assignment_id,
        null as supplementary_assignment_id,
        a.assignable_id::varchar as assignable_id,
        a.created_at,
        a.assigned_at,
        a.updated_at,
        o.hris_organization_user_id,
        a.assigned_by_hris_organization_user_id,
        a.organization_id,
        'journey' as assignment_type
    from {{ ref('stg_deel_hr_suite__assignments') }} as a
        inner join organization_users as o
            on a.assignee_hris_organization_user_id = o.hris_organization_user_id
    where a.assignable_type = 'journey'
    qualify
        row_number()
            over (partition by a.assignable_id, o.hris_organization_user_id, a.created_at order by a.created_at desc)
        = 1
),

careers as (
    select
        role_card_levels.role_card_id::varchar as assignment_id,
        role_card_levels.role_card_level_id as supplementary_assignment_id,
        role_card_levels.role_card_id::varchar as assignable_id,
        role_card_levels.created_at,
        role_card_levels.created_at as assigned_at,
        role_card_levels.updated_at,
        organization_users.hris_organization_user_id,
        role_card_levels.assigned_by_hris_organization_user_id,
        organization_users.organization_id,
        'career' as assignment_type
    from {{ ref('stg_deel_hr_suite__hris_organization_user_role_card_levels') }} as role_card_levels
        inner join organization_users
            on role_card_levels.hris_organization_user_id = organization_users.hris_organization_user_id
),

reviews as (
    select
        a.assignment_id as assignment_id,
        null as supplementary_assignment_id,
        a.assignable_id::varchar as assignable_id,
        a.created_at,
        a.assigned_at,
        a.updated_at,
        o.hris_organization_user_id,
        a.assigned_by_hris_organization_user_id,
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
        a.assignment_id as assignment_id,
        null as supplementary_assignment_id,
        a.assignable_id::varchar as assignable_id,
        a.created_at,
        a.assigned_at,
        a.updated_at,
        o.hris_organization_user_id,
        a.assigned_by_hris_organization_user_id,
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

learning_programs as (
    select
        a.assignment_id as assignment_id,
        null as supplementary_assignment_id,
        a.assignable_id::varchar as assignable_id,
        a.created_at,
        a.assigned_at,
        a.updated_at,
        o.hris_organization_user_id,
        a.assigned_by_hris_organization_user_id,
        a.organization_id,
        'learning_program' as assignment_type
    from {{ ref('stg_deel_hr_suite__assignments') }} as a
        inner join organization_users as o
            on a.assignee_hris_organization_user_id = o.hris_organization_user_id
    where a.assignable_type = 'learningprogram'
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
    union all
    select * from learning_programs
),

completions as (
    select
        u.*,
        min(c.created_at) as started_at,
        max(iff(c.percentage >= 100, c.updated_at, null)) as completed_at
    from union_cte as u
        left join {{ ref('stg_deel_hr_suite__completion_scopes') }} as s
            on u.assignment_id = s.scopeable_id
        left join {{ ref('int_deel_engage_completions') }} as c
            on
                s.completion_id = c.completion_id
                and lower(c.completable_type) in ('journey', 'learningprogram')
    group by all
),

names as (
    select
        c.*,
        concat(hp.first_name, ' ', hp.last_name) as assignee_name,
        hp.email as assignee_email
    from completions as c
        left join {{ ref('stg_deel_public__hris_organization_users') }} as u
            on c.hris_organization_user_id = u.hris_organization_user_id
        left join {{ ref('int_hris_profiles') }} as hp
            on u.hris_profile_id = hp.hris_profile_id
),

survey_submissions as (
    select
        assignment_id,
        submitted_date,
        created_date
    from {{ ref('stg_deel_hr_suite__survey_submissions') }}
    where submitted_by_hris_organization_user_id is not null
    qualify row_number() over (
        partition by assignment_id
        order by submitted_date asc
    ) = 1
),

review_task_completions as (
    select
        rct.assignment_id,
        min(c.created_at) as assignment_started_at,
        max(iff(c.percentage >= 100, c.updated_at, null)) as assignment_completed_at
    from {{ ref('stg_deel_hr_suite__review_cycle_tasks') }} as rct
        left join {{ ref('int_deel_engage_completions') }} as c
            on rct.review_cycle_task_id = c.completable_id and c.completable_type = 'ReviewCycleTask'
    group by 1
),

supplementary_completions as (
    select
        assignment_id,
        assignment_started_at as started_at,
        assignment_completed_at as completed_at
    from review_task_completions

    union all

    select
        assignment_id,
        created_date as started_at,
        submitted_date as completed_at
    from survey_submissions
),

issued_certificates as (
    select
        issued.assignment_id,
        issued.received_by_hris_organization_user_id,
        listagg(certs.title, ' | ') as issued_certificates
    from {{ ref('stg_deel_hr_suite__issued_certificates') }} as issued
        inner join {{ ref('stg_deel_hr_suite__certificates') }} as certs
            on issued.certificate_id = certs.certificates_id
    where certs.marked_as_deleted_by_hris_organization_user_id is null
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['names.assignment_id', 'names.hris_organization_user_id', 'names.created_at']) }} as unique_key,
        names.assignment_id,
        names.supplementary_assignment_id,
        names.assignable_id,
        names.created_at,
        names.assigned_at,
        names.updated_at,
        names.hris_organization_user_id,
        names.assignee_name,
        names.assignee_email,
        names.organization_id,
        names.assignment_type,
        names.assigned_by_hris_organization_user_id,
        coalesce(names.started_at, supplementary.started_at) as started_at,
        coalesce(names.completed_at, supplementary.completed_at) as completed_at,
        certs.issued_certificates
    from names
        left join supplementary_completions as supplementary
            on names.assignment_id = supplementary.assignment_id
        left join issued_certificates as certs
            on
                names.assignment_id = certs.assignment_id
                and names.hris_organization_user_id = certs.received_by_hris_organization_user_id
    where
        {{ filter_out_test_org_id('names.organization_id ') }}
        and names.organization_id in (select pa.organization_id from product_activations as pa)
)

select * from final
