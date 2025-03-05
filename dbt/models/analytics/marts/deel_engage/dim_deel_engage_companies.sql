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
        company_id,
        min(created_at) as first_assignment_created_at,
        min(case when assignment_type = 'career' then created_at end) as first_career_assignment_at,
        min(case when assignment_type = 'goal' then created_at end) as first_goal_assignment_at,
        min(case when assignment_type = 'journey' then created_at end) as first_journey_assignment_at,
        min(case when assignment_type = 'survey' then created_at end) as first_survey_assignment_at,
        min(case when assignment_type = 'review' then created_at end) as first_review_assignment_at
    from {{ ref('int_deel_engage_assignments') }}
    group by 1
),

rank_assignments as (
    select
        company_id,
        created_at,
        row_number() over (partition by company_id order by created_at asc) as order_rank_asc
    from {{ ref('int_deel_engage_assignments') }}
),

assignments_fifty as (
    select distinct
        company_id,
        case when order_rank_asc = 50 then created_at end as fiftieth_assignment_at
    from rank_assignments

),

assignments_tenth as (
    select distinct
        company_id,
        case when order_rank_asc = 10 then created_at end as tenth_assignment_at
    from rank_assignments
),

engage_enabled as (
    select distinct
        organization_id,
        onboarding_step_completed_date
    from {{ ref('dim_deel_engage_cs_onboarding_organizations') }}
    where onboarding_step = 'engage_enabled'
),

order_form as (
    select
        organization_id,
        coalesce(min(date(signed_at)), min(product_start_date)) as signed_date,
        min(product_start_date) as product_start_date
    from {{ ref('rpt_order_form_line_items') }}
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

final as (
    select
        companies.company_id,
        companies.deel_organization_id,
        companies.company_name,
        companies.preferred_locale,
        companies.deel_environment_slug,
        companies.auto_generated_default_tz_name,
        companies.default_timezone_name,
        companies.created_at,
        companies.updated_at,
        companies.switch_to_company_users_by_company_index_at,
        companies._fivetran_synced,
        engage_enabled.onboarding_step_completed_date as engage_enabled_date,
        order_form.signed_date,
        order_form.product_start_date,
        first_workers.first_worker_assigned_date,
        first_assignment.first_assignment_created_at,
        first_assignment.first_career_assignment_at,
        first_assignment.first_goal_assignment_at,
        first_assignment.first_journey_assignment_at,
        first_assignment.first_survey_assignment_at,
        first_assignment.first_review_assignment_at,
        assignments_fifty.fiftieth_assignment_at,
        assignments_tenth.tenth_assignment_at,
        datediff(days, order_form.signed_date, order_form.product_start_date) as days_signed_to_start,
        datediff(days, order_form.product_start_date, engage_enabled.onboarding_step_completed_date) as days_start_to_enabled,
        datediff(days, engage_enabled.onboarding_step_completed_date, first_workers.first_worker_assigned_date) as days_enabled_to_worker,
        datediff(days, first_workers.first_worker_assigned_date, first_assignment.first_assignment_created_at) as days_worker_to_assignment,
        datediff(days, engage_enabled.onboarding_step_completed_date, first_assignment.first_assignment_created_at) as days_to_first_assignment,
        datediff(days, engage_enabled.onboarding_step_completed_date, first_assignment.first_career_assignment_at) as days_to_first_career_assignment,
        datediff(days, engage_enabled.onboarding_step_completed_date, first_assignment.first_goal_assignment_at) as days_to_first_goal_assignment,
        datediff(days, engage_enabled.onboarding_step_completed_date, first_assignment.first_journey_assignment_at)
            as days_to_first_journ_assignment,
        datediff(days, engage_enabled.onboarding_step_completed_date, first_assignment.first_survey_assignment_at) as days_to_first_survey_assignment,
        datediff(days, engage_enabled.onboarding_step_completed_date, first_assignment.first_review_assignment_at) as days_to_first_review_assignment,
        coalesce(company_admin_infos.is_paying, false) as is_paying
    from {{ ref('stg_deel_engage__companies') }} as companies
        left join {{ ref('stg_deel_engage__misc_company_administrative_infos') }} as company_admin_infos
            on companies.company_id = company_admin_infos.company_id
        left join first_assignment
            on companies.company_id = first_assignment.company_id
        left join assignments_fifty
            on
                companies.company_id = assignments_fifty.company_id
                and assignments_fifty.fiftieth_assignment_at is not null --this is to avoid duplicate orgs
        left join assignments_tenth
            on
                companies.company_id = assignments_tenth.company_id
                and assignments_tenth.tenth_assignment_at is not null -- this is to avoid duplicate orgs
        left join engage_enabled
            on
                companies.deel_organization_id = engage_enabled.organization_id
        left join order_form
            on
                companies.deel_organization_id = order_form.organization_id
        left join first_workers
            on
                companies.deel_organization_id = first_workers.organization_id
)

select * from final
