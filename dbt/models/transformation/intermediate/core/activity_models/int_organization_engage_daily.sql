-- int_organization_engage_daily.sql

{{
  config(
    materialized = 'view',
    schema = 'core',
    tags = ['daily', 'core', 'engage']
  )
}}

-- TBA: deel_engage_survey
-- TBA: deel_question_bank
-- TBA: deel_learning_ai
{% set products = [
    'deel_engage_performance',
    'deel_engage_career',
    'deel_engage_learning'
] %}

with date_spine as ( -- import date values for date spine
    select
        date,
        'hris_people_software' as business_unit,
        'eng' as primary_product_code
    from {{ ref('int_date') }}
    where date <= current_date()
),

deel_engage_companies as ( -- some organizations have multiple zavvy companies, we need to select the most recent one
    select
        company_id,
        deel_organization_id
    from {{ ref('stg_deel_engage__companies') }}
    qualify row_number() over (partition by deel_organization_id order by created_at desc) = 1
),

deel_engage_performance_goals as ( -- count of goals created
    select
        companies.deel_organization_id as organization_id,
        goals.created_at::date as created_date,
        count(goals.goal_id) as count_performance_goals
    from {{ ref('stg_deel_engage__goals') }} as goals
        inner join {{ ref('stg_deel_engage__companies') }} as companies
            on goals.company_id = companies.company_id
    group by companies.deel_organization_id, goals.created_at::date
),

deel_engage_performance_goal_reports as ( -- count of goal reports created
    select
        companies.deel_organization_id as organization_id,
        goal_reports.report_created_at::date as created_date,
        count(goal_reports.goal_report_id) as count_performance_goal_reports
    from {{ ref('stg_deel_engage__goal_reports') }} as goal_reports
        inner join {{ ref('stg_deel_engage__companies') }} as companies
            on goal_reports.company_id = companies.company_id
    group by companies.deel_organization_id, goal_reports.report_created_at::date

),

ai_created_career_paths as ( -- count of career paths created by AI
    select
        aicr.organization_id,
        aic.created_at::date as created_date,
        count(aic.ai_creation_id) as count_ai_created_career_paths
    from {{ ref('stg_deel_hr_suite__ai_creations') }} as aic
        left join {{ ref('stg_deel_hr_suite__ai_creation_requests') }} as aicr
            on aic.ai_creation_request_id = aicr.ai_creation_request_id
    where lower(aic.ai_creatable_type) = 'role_card'
    group by aicr.organization_id, aic.created_at::date
),

deel_engage_career_assignments as ( -- count of career assignments
    select
        companies.deel_organization_id as organization_id,
        role_cards.created_at::date as created_date,
        count(role_cards.company_user_role_card_level_id) as count_career_assignments
    from {{ ref('stg_deel_engage__company_user_role_card_levels') }} as role_cards
        inner join {{ ref('stg_deel_engage__company_users') }} as company_users
            on role_cards.company_user_id = company_users.company_user_id
        inner join {{ ref('stg_deel_engage__companies') }} as companies
            on company_users.company_id = companies.company_id
    group by companies.deel_organization_id, role_cards.created_at::date
),

deel_engage_career_frameworks as ( -- count of career frameworks
    select
        companies.deel_organization_id as organization_id,
        role_card_groups.created_at::date as created_date,
        count(role_card_groups.role_card_group_id) as count_career_frameworks
    from {{ ref('stg_deel_engage__role_card_groups') }} as role_card_groups
        inner join {{ ref('stg_deel_engage__companies') }} as companies
            on role_card_groups.company_id = companies.company_id
    group by companies.deel_organization_id, role_card_groups.created_at::date
),

deel_engage_career_paths as ( -- count of career paths
    select
        companies.deel_organization_id as organization_id,
        role_cards.created_at::date as created_date,
        count(distinct role_cards.role_card_id) as count_career_paths
    from {{ ref('stg_deel_engage__role_cards') }} as role_cards
        inner join {{ ref('stg_deel_engage__companies') }} as companies
            on role_cards.company_id = companies.company_id
    group by companies.deel_organization_id, role_cards.created_at::date
),

deel_engage_career_competencies as ( -- count of total competencies on career path
    select
        companies.deel_organization_id as organization_id,
        competencies.created_at::date as created_date,
        count(distinct competencies.competency_id) as count_career_competencies
    from {{ ref('int_deel_engage_career_competencies') }} as competencies
        inner join {{ ref('stg_deel_engage__companies') }} as companies
            on competencies.company_id = companies.company_id
    group by companies.deel_organization_id, competencies.created_at::date
),

completed_feedback_cycles as ( -- fetching all completed feedback cycles
    select
        feedback_cycle_id,
        company_id,
        feedback_cycle_completed_at
    from {{ ref('int_deel_engage_feedback_cycle_task_hierarchy') }}
    where is_feedback_cycle_completed
    group by all
),

deel_engage_performance_completed_feedback_cycles as ( -- count of completed performance feedback cycles
    select
        companies.deel_organization_id as organization_id,
        completed_feedback_cycles.feedback_cycle_completed_at::date as completed_date,
        count(completed_feedback_cycles.feedback_cycle_id) as count_performance_feedback_cycles
    from completed_feedback_cycles
        inner join {{ ref('stg_deel_engage__companies') }} as companies
            on completed_feedback_cycles.company_id = companies.company_id
    group by companies.deel_organization_id, completed_feedback_cycles.feedback_cycle_completed_at::date

),

deel_engage_performance_feedback_cycle_reports as ( -- count of feedback cycle reports created
    select
        companies.deel_organization_id as organization_id,
        feedback_cycle_reports.created_at::date as created_date,
        count(feedback_cycle_reports.feedback_cycle_report_id) as count_performance_feedback_cycle_reports
    from {{ ref('stg_deel_engage__feedback_cycle_reports') }} as feedback_cycle_reports
        inner join {{ ref('stg_deel_engage__feedback_cycles') }} as feedback_cycles
            on feedback_cycle_reports.feedback_cycle_id = feedback_cycles.feedback_cycle_id
        inner join {{ ref('stg_deel_engage__companies') }} as companies
            on feedback_cycles.company_id = companies.company_id
    group by companies.deel_organization_id, feedback_cycle_reports.created_at::date
),

deel_engage_career_career_level_resources as ( -- count of total resources on career level
    select
        companies.deel_organization_id as organization_id,
        resources.created_at::date as created_date,
        count(resources.linkable_id) as count_career_career_level_resources
    from {{ ref('stg_deel_engage__linked_resources') }} as resources
        inner join {{ ref('stg_deel_engage__role_card_levels') }} as role_card_levels
            on
                resources.linkable_id = role_card_levels.role_card_level_id
                and resources.linkable_type = 'role_card_level'
        inner join {{ ref('stg_deel_engage__companies') }} as companies
            on resources.company_id = companies.company_id
    group by companies.deel_organization_id, resources.created_at::date
),

hr_suite_active_user_snapshots as (
    select
        companies.deel_organization_id as organization_id,
        active_user_snapshots.created_at::date as created_date,
        active_user_snapshots.total_active_worker_users_count
    from {{ ref('stg_deel_public__hr_suite_active_user_snapshots') }} as active_user_snapshots
        inner join deel_engage_companies as companies
            on
                active_user_snapshots.organization_id = companies.deel_organization_id
                and active_user_snapshots.total_active_worker_users_count >= 0
),

engage_pricing as ( -- fetching the pricing plan fee for each organization
    select
        pricing.pricing_plan_fee,
        pricing_applied.organization_id
    from {{ ref('stg_deel_public__pricing_applied') }} as pricing_applied
        inner join {{ ref('stg_deel_public__pricing') }} as pricing
            on pricing_applied.pricing_id = pricing.pricing_id
        inner join {{ ref('stg_deel_public__pricing_breakpoint') }} as pricing_bp
            on pricing.pricing_id = pricing_bp.pricing_id
    where lower(pricing_applied.product_type) = 'deel_engage'
),

engage_event_data as ( -- pulling engage product events for the organization
    select
        organization_id,
        created_at,
        iff(payload['activated']::boolean = true, 'activated', 'deactivated') as status,
        lower(payload['product']::varchar) as product
    from {{ ref('stg_deel_public__organization_events') }}
    where lower(payload['product']::varchar) in ('{{ products | join("','") }}')
),

performance_product_usage as ( -- usage periods for performance product
    select
        organization_id,
        min(case when status = 'activated' then created_at end) as activation_date,
        max(case
            when
                status = 'deactivated'
                and not exists (
                    select 1
                    from engage_event_data as t2
                    where
                        t2.organization_id = t1.organization_id
                        and t2.product = t1.product
                        and t2.created_at > t1.created_at
                        and t2.status = 'activated'
                )
                then created_at
            else current_date()
        end) as deactivation_date
    from engage_event_data as t1
    where product = 'deel_engage_performance'
    group by organization_id
),

career_product_usage as ( -- usage periods for career product
    select
        organization_id,
        min(case when status = 'activated' then created_at end) as activation_date,
        max(case
            when
                status = 'deactivated'
                and not exists (
                    select 1
                    from engage_event_data as t2
                    where
                        t2.organization_id = t1.organization_id
                        and t2.product = t1.product
                        and t2.created_at > t1.created_at
                        and t2.status = 'activated'
                )
                then created_at
            else current_date()
        end) as deactivation_date
    from engage_event_data as t1
    where product = 'deel_engage_career'
    group by organization_id
),

learning_product_usage as ( -- usage periods for learning product
    select
        organization_id,
        min(case when status = 'activated' then created_at end) as activation_date,
        max(case
            when
                status = 'deactivated'
                and not exists (
                    select 1
                    from engage_event_data as t2
                    where
                        t2.organization_id = t1.organization_id
                        and t2.product = t1.product
                        and t2.created_at > t1.created_at
                        and t2.status = 'activated'
                )
                then created_at
            else current_date()
        end) as deactivation_date
    from engage_event_data as t1
    where product = 'deel_engage_learning'
    group by organization_id
),

unified_product_usage as ( -- combining all product usage periods into a single table
    select * from performance_product_usage
    union all
    select * from career_product_usage
    union all
    select * from learning_product_usage
),

overall_engage_usage as ( -- finding the overall earliest activation and latest deactivation for each organization accross all products
    select
        organization_id,
        min(activation_date::date) as engage_activation_date,
        max(deactivation_date::date) as engage_deactivation_date
    from unified_product_usage
    group by organization_id
),

joined_data_spine as ( -- generating the date spine with the active periods
    select
        date_spine.date as reporting_date,
        date_spine.business_unit,
        date_spine.primary_product_code,
        coalesce(overall_engage_usage.organization_id::text, 'no_organization_attributed') as organization_id
    from date_spine
        inner join overall_engage_usage
            on date_spine.date between overall_engage_usage.engage_activation_date and overall_engage_usage.engage_deactivation_date
),

-- NOTE: multiple asof joins on one cte affect the condition of the join
-- therefore we need to create a separate cte for each product
-- to understand the asof join, refer to the snowflake documentation below
-- https://docs.snowflake.com/en/user-guide/querying-time-series-data#filling-gaps-in-data-with-asof-join

engage_performance_locf as ( -- last observation carried forward for performance product
    select
        joined_data_spine.organization_id,
        joined_data_spine.reporting_date,
        engage_performance_data.status as engage_performance_status
    from joined_data_spine
        asof join (
            select *
            from engage_event_data
            where product = 'deel_engage_performance'
        ) as engage_performance_data
            match_condition (joined_data_spine.reporting_date >= engage_performance_data.created_at)
            on joined_data_spine.organization_id = engage_performance_data.organization_id
),

engage_career_locf as ( -- last observation carried forward for career product
    select
        joined_data_spine.organization_id,
        joined_data_spine.reporting_date,
        engage_career_data.status as engage_career_status
    from joined_data_spine
        asof join (
            select *
            from engage_event_data
            where product = 'deel_engage_career'
        ) as engage_career_data
            match_condition (joined_data_spine.reporting_date >= engage_career_data.created_at)
            on joined_data_spine.organization_id = engage_career_data.organization_id
),

engage_learning_locf as ( -- last observation carried forward for learning product
    select
        joined_data_spine.organization_id,
        joined_data_spine.reporting_date,
        engage_learning_data.status as engage_learning_status
    from joined_data_spine
        asof join (
            select *
            from engage_event_data
            where product = 'deel_engage_learning'
        ) as engage_learning_data
            match_condition (joined_data_spine.reporting_date >= engage_learning_data.created_at)
            on joined_data_spine.organization_id = engage_learning_data.organization_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['joined_data_spine.reporting_date',
             'joined_data_spine.organization_id',
             'joined_data_spine.business_unit',
             'joined_data_spine.primary_product_code']
            ) }} as unique_key,
        joined_data_spine.reporting_date,
        joined_data_spine.business_unit,
        joined_data_spine.primary_product_code,
        joined_data_spine.organization_id,

        -- deel engage status
        coalesce(engage_performance_locf.engage_performance_status, 'not_yet_activated') as engage_performance_status,
        coalesce(engage_career_locf.engage_career_status, 'not_yet_activated') as engage_career_status,
        coalesce(engage_learning_locf.engage_learning_status, 'not_yet_activated') as engage_learning_status,
        -- to determine if deel engage is enabled
        -- A OR B OR C = true
        -- NOT A AND NOT B AND NOT C = false
        -- not yet activated is considered as false
        case
            when
                coalesce(engage_performance_locf.engage_performance_status, 'not_yet_activated') = 'activated'
                or coalesce(engage_career_locf.engage_career_status, 'not_yet_activated') = 'activated'
                or coalesce(engage_learning_locf.engage_learning_status, 'not_yet_activated') = 'activated'
                then true
            when
                coalesce(engage_performance_locf.engage_performance_status, 'not_yet_activated') = 'deactivated'
                and coalesce(engage_career_locf.engage_career_status, 'not_yet_activated') = 'deactivated'
                and coalesce(engage_learning_locf.engage_learning_status, 'not_yet_activated') = 'deactivated'
                then false
            else false
        end as is_deel_engage_enabled,
        -- career
        coalesce(deel_engage_career_assignments.count_career_assignments, 0) as count_career_assignments,
        coalesce(deel_engage_career_paths.count_career_paths, 0) as count_career_paths,
        coalesce(ai_created_career_paths.count_ai_created_career_paths, 0) as count_ai_created_career_paths,
        coalesce(deel_engage_career_frameworks.count_career_frameworks, 0) as count_career_frameworks,
        coalesce(deel_engage_career_competencies.count_career_competencies, 0) as count_career_competencies,
        coalesce(deel_engage_career_career_level_resources.count_career_career_level_resources, 0) as count_career_career_level_resources,

        -- learning

        -- performance
        coalesce(feedback_cycle_reports.count_performance_feedback_cycle_reports, 0) as count_performance_feedback_cycle_reports,
        coalesce(completed_feedback_cycles.count_performance_feedback_cycles, 0) as count_performance_feedback_cycles,
        coalesce(deel_engage_performance_goals.count_performance_goals, 0) as count_performance_goals,
        coalesce(deel_engage_performance_goal_reports.count_performance_goal_reports, 0) as count_performance_goal_reports,

        -- misc
        coalesce(hr_suite_active_user_snapshots.total_active_worker_users_count, 0) as total_active_worker_users_count,
        engage_pricing.pricing_plan_fee
    from joined_data_spine
        left join engage_performance_locf
            on
                joined_data_spine.reporting_date = engage_performance_locf.reporting_date
                and joined_data_spine.organization_id = engage_performance_locf.organization_id
        left join engage_career_locf
            on
                joined_data_spine.reporting_date = engage_career_locf.reporting_date
                and joined_data_spine.organization_id = engage_career_locf.organization_id
        left join engage_learning_locf
            on
                joined_data_spine.reporting_date = engage_learning_locf.reporting_date
                and joined_data_spine.organization_id = engage_learning_locf.organization_id
        left join deel_engage_career_assignments
            on
                joined_data_spine.reporting_date = deel_engage_career_assignments.created_date
                and joined_data_spine.organization_id = deel_engage_career_assignments.organization_id
        left join deel_engage_career_paths
            on
                joined_data_spine.reporting_date = deel_engage_career_paths.created_date
                and joined_data_spine.organization_id = deel_engage_career_paths.organization_id
        left join hr_suite_active_user_snapshots
            on
                joined_data_spine.reporting_date = hr_suite_active_user_snapshots.created_date
                and joined_data_spine.organization_id = hr_suite_active_user_snapshots.organization_id
        -- we don't have historical pricing yet
        left join engage_pricing
            on
                joined_data_spine.organization_id = engage_pricing.organization_id
        left join ai_created_career_paths
            on
                joined_data_spine.reporting_date = ai_created_career_paths.created_date
                and joined_data_spine.organization_id = ai_created_career_paths.organization_id
        left join deel_engage_career_frameworks
            on
                joined_data_spine.reporting_date = deel_engage_career_frameworks.created_date
                and joined_data_spine.organization_id = deel_engage_career_frameworks.organization_id
        left join deel_engage_career_competencies
            on
                joined_data_spine.reporting_date = deel_engage_career_competencies.created_date
                and joined_data_spine.organization_id = deel_engage_career_competencies.organization_id
        left join deel_engage_performance_feedback_cycle_reports as feedback_cycle_reports
            on
                joined_data_spine.reporting_date = feedback_cycle_reports.created_date
                and joined_data_spine.organization_id = feedback_cycle_reports.organization_id
        left join deel_engage_performance_completed_feedback_cycles as completed_feedback_cycles
            on
                joined_data_spine.reporting_date = completed_feedback_cycles.completed_date
                and joined_data_spine.organization_id = completed_feedback_cycles.organization_id
        left join deel_engage_performance_goal_reports
            on
                joined_data_spine.reporting_date = deel_engage_performance_goal_reports.created_date
                and joined_data_spine.organization_id = deel_engage_performance_goal_reports.organization_id
        left join deel_engage_performance_goals
            on
                joined_data_spine.reporting_date = deel_engage_performance_goals.created_date
                and joined_data_spine.organization_id = deel_engage_performance_goals.organization_id
        left join deel_engage_career_career_level_resources
            on
                joined_data_spine.reporting_date = deel_engage_career_career_level_resources.created_date
                and joined_data_spine.organization_id = deel_engage_career_career_level_resources.organization_id
)


select * from final
