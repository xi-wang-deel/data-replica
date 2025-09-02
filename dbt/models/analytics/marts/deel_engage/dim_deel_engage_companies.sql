-- dim_deel_engage_companies

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

with first_assignment as (
    select
        organization_id,
        min(created_at) as first_assignment_created_at,
        min(case when assignment_type = 'career' then created_at end) as first_career_assignment_at,
        min(case when assignment_type = 'goal' then created_at end) as first_goal_assignment_at,
        min(case when assignment_type = 'journey' then created_at end) as first_journey_assignment_at,
        min(case when assignment_type = 'survey' then created_at end) as first_survey_assignment_at,
        min(case when assignment_type = 'review' then created_at end) as first_review_assignment_at,
        min(case when assignment_type = 'learning_program' then created_at end) as first_learning_program_assignment_at
    from {{ ref('int_deel_engage_assignments') }}
    group by 1
),

rank_assignments as (
    select
        organization_id,
        created_at,
        row_number() over (
            partition by organization_id
            order by created_at asc
        ) as order_rank_asc
    from {{ ref('int_deel_engage_assignments') }}
),

assignments_fifty as (
    select distinct
        organization_id,
        case when order_rank_asc = 50 then created_at end as fiftieth_assignment_at
    from rank_assignments

),

assignments_tenth as (
    select distinct
        organization_id,
        case when order_rank_asc = 10 then created_at end as tenth_assignment_at
    from rank_assignments
),

engage_enabled as (
    select distinct
        organization_id,
        engage_enabled_date,
        performance_reporting_date,
        career_reporting_date,
        learning_reporting_date,
        survey_reporting_date
    from {{ ref('int_deel_engage_engage_enabled') }}

),

order_form as (
    select
        organization_id,
        coalesce(min(date(signed_date)), min(product_start_date)) as signed_date,
        min(product_start_date) as product_start_date
    from {{ ref('int_order_form_line_items') }}
    where product_code = 'ENG'
    group by 1

),

workers_snapshot as ( --- get the maxmum timestamp from the snapshot table
    select
        organization_id,
        total_active_worker_users_count,
        date(created_at) as created_date,
        max(created_at) as max_created_at
    from {{ ref('stg_deel_public__hr_suite_active_user_snapshots') }}
    where total_active_worker_users_count >= 0
    group by 1, 2, 3
    order by 1, 3

),

first_workers as ( --- get the first instance of a worker that is assigned
    select
        organization_id,
        min(created_date) as first_worker_assigned_date
    from workers_snapshot
    where total_active_worker_users_count > 0
    group by 1
),

success_handoff as (
    select
        organization_id,
        onboarding_step_completed_date as success_handoff_date
    from {{ ref('dim_deel_engage_cs_onboarding_organizations') }}
    where onboarding_step = 'success_handoff'

),

percentage_workers as (
    select
        reporting_date,
        organization_id,
        total_active_worker_users_count,
        total_seats,
        total_active_worker_users_count / nullifzero(total_seats) as workers_seats_ratio
    from {{ ref('int_organization_engage_daily') }}

),

active_orgs as (
    select
        organization_id,
        min(reporting_date) as org_activated_date --- date when at least 30% of workered were activated
    from percentage_workers
    where workers_seats_ratio >= 0.30 -- current qualifier of 30% of committed workers activated
    group by 1

),

churn_events as (
    select
        organization_id,
        min(reporting_date) as churn_date
    from (
        select
            organization_id,
            reporting_date,
            is_deel_engage_enabled,
            lag(is_deel_engage_enabled) over (partition by organization_id order by reporting_date) as prev_enabled
        from {{ ref('int_organization_engage_daily') }}
    )
    where prev_enabled = true and is_deel_engage_enabled = false
    group by all
),

company_adoption as (

    select
        organization_id,
        adopted_date,
        workers_when_adopted,
        total_active_worker_users_count
    from {{ ref('int_deel_engage_adoption') }}

),

admins as (
    select
        a.organization_id,
        a.profile_id,
        p.email
    from {{ ref('int_role_assignments') }} as a
        left join {{ ref('int_profile') }} as p
            on a.profile_id = p.profile_id
    where
        a.role_name = 'Deel Engage Admin'
        and p.email is not null
),

creators as (
    select
        ajc.organization_id,
        u.profile_id,
        count(*) as creation_count
    from (
        select
            organization_id,
            hris_organization_user_id
        from {{ ref('int_deel_engage_user_activity_daily') }}
        where action in (
            'learning_journey_created',
            'career_path_created',
            'survey_created',
            'career_framework_created',
            'performance_goal_cycle_created'
        )
    ) as ajc
        left join {{ ref('stg_deel_public__hris_organization_users') }} as u
            on ajc.hris_organization_user_id = u.hris_organization_user_id
    where u.profile_id is not null
    group by 1, 2
),

all_potential_admins as (
    select
        coalesce(admins.organization_id, creators.organization_id) as organization_id,
        coalesce(admins.profile_id, creators.profile_id) as profile_id,
        coalesce(admins.email, p.email) as email,
        (admins.profile_id is not null) as is_official_admin,
        creators.creation_count
    from admins
        full outer join creators
            on
                admins.organization_id = creators.organization_id
                and admins.profile_id = creators.profile_id
        left join {{ ref('int_profile') }} as p
            on creators.profile_id = p.profile_id and admins.profile_id is null
    where coalesce(admins.email, p.email) is not null
),

engage_admin as (
    select
        organization_id,
        email as engage_admin_email
    from all_potential_admins
    qualify row_number() over (
        partition by organization_id order by is_official_admin desc, creation_count desc nulls last
    ) = 1
),


final as (
    select
        orgs.organization_id,
        -- engage enabled dates
        engage_enabled.engage_enabled_date,
        engage_enabled.performance_reporting_date as performance_module_enabled_at,
        engage_enabled.career_reporting_date as career_module_enabled_at,
        engage_enabled.learning_reporting_date as learning_module_enabled_at,
        engage_enabled.survey_reporting_date as survey_module_enabled_at,
        success_handoff.success_handoff_date,
        -- order form dates
        order_form.signed_date,
        order_form.product_start_date,
        -- first workers activated
        first_workers.first_worker_assigned_date,
        active_orgs.org_activated_date,
        company_adoption.adopted_date,
        -- first assignments created
        first_assignment.first_assignment_created_at,
        first_assignment.first_career_assignment_at,
        first_assignment.first_goal_assignment_at,
        first_assignment.first_journey_assignment_at,
        first_assignment.first_survey_assignment_at,
        first_assignment.first_review_assignment_at,
        first_assignment.first_learning_program_assignment_at,
        assignments_fifty.fiftieth_assignment_at,
        assignments_tenth.tenth_assignment_at,
        -- onboarding metrics
        datediff(days, order_form.signed_date, order_form.product_start_date) as days_signed_to_start,
        datediff(days, order_form.product_start_date, engage_enabled.engage_enabled_date) as days_start_to_enabled,
        datediff(days, engage_enabled.engage_enabled_date, engage_enabled.performance_reporting_date) as days_enabled_to_performance_module,
        datediff(days, engage_enabled.engage_enabled_date, engage_enabled.career_reporting_date) as days_enabled_to_career_module,
        datediff(days, engage_enabled.engage_enabled_date, engage_enabled.learning_reporting_date) as days_enabled_to_learning_module,
        datediff(days, engage_enabled.engage_enabled_date, engage_enabled.survey_reporting_date) as days_enabled_to_survey_module,
        datediff(days, engage_enabled.engage_enabled_date, first_workers.first_worker_assigned_date) as days_enabled_to_worker,
        datediff(days, first_workers.first_worker_assigned_date, success_handoff.success_handoff_date) as days_workers_to_success_handoff,
        datediff(days, engage_enabled.engage_enabled_date, success_handoff.success_handoff_date) as days_enabled_to_success_handoff,
        --- adoption metrics
        datediff(days, first_workers.first_worker_assigned_date, active_orgs.org_activated_date) as days_first_worker_to_activated,
        datediff(days, first_workers.first_worker_assigned_date, first_assignment.first_assignment_created_at) as days_worker_to_assignment,
        datediff(days, engage_enabled.engage_enabled_date, first_assignment.first_assignment_created_at) as days_to_first_assignment,
        datediff(days, engage_enabled.engage_enabled_date, first_assignment.first_career_assignment_at) as days_to_first_career_assignment,
        datediff(days, engage_enabled.engage_enabled_date, first_assignment.first_goal_assignment_at) as days_to_first_goal_assignment,
        datediff(days, engage_enabled.engage_enabled_date, first_assignment.first_journey_assignment_at)
            as days_to_first_journ_assignment,
        datediff(days, engage_enabled.engage_enabled_date, first_assignment.first_survey_assignment_at) as days_to_first_survey_assignment,
        datediff(days, engage_enabled.engage_enabled_date, first_assignment.first_review_assignment_at) as days_to_first_review_assignment,
        datediff(days, engage_enabled.engage_enabled_date, first_assignment.first_learning_program_assignment_at)
            as days_to_first_learning_program_assignment,
        datediff(days, engage_enabled.engage_enabled_date, company_adoption.adopted_date) as days_to_adopted_timestamp,
        --- churn metrics
        churn_events.churn_date,
        case
            when
                churn_events.churn_date is not null
                and success_handoff.success_handoff_date is not null
                then churn_events.churn_date < success_handoff.success_handoff_date
        end as churned_before_success_handoff,

        -- misc
        company_adoption.workers_when_adopted,
        engage_admin.engage_admin_email
    from {{ ref('base_organization') }} as orgs
        left join first_assignment
            on orgs.organization_id = first_assignment.organization_id
        left join assignments_fifty
            on
                orgs.organization_id = assignments_fifty.organization_id
                and assignments_fifty.fiftieth_assignment_at is not null --this is to avoid duplicate orgs
        left join assignments_tenth
            on
                orgs.organization_id = assignments_tenth.organization_id
                and assignments_tenth.tenth_assignment_at is not null -- this is to avoid duplicate orgs
        left join engage_enabled
            on
                orgs.organization_id = engage_enabled.organization_id
        left join order_form
            on
                orgs.organization_id = order_form.organization_id
        left join first_workers
            on
                orgs.organization_id = first_workers.organization_id
        left join success_handoff
            on
                orgs.organization_id = success_handoff.organization_id
        left join active_orgs
            on
                orgs.organization_id = active_orgs.organization_id
        left join churn_events
            on
                orgs.organization_id = churn_events.organization_id
        left join company_adoption
            on
                orgs.organization_id = company_adoption.organization_id
        left join engage_admin
            on
                orgs.organization_id = engage_admin.organization_id
)

select * from final
