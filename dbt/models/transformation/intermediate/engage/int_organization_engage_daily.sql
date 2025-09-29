-- int_organization_engage_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

-- TBA: deel_question_bank
-- TBA: deel_learning_ai   
{% set products = [
    'deel_engage_performance',
    'deel_engage_career',
    'deel_engage_learning',
    'deel_engage_surveys'
] %}

with date_spine as ( -- import date values for date spine
    select
        date,
        'hris_people_software' as business_unit,
        'eng' as primary_product_code
    from {{ ref('int_date') }}
    where date <= current_date()
),

deel_engage_automations as ( -- count of automations
    select
        companies.deel_organization_id as organization_id,
        automations.created_at::date as created_date,
        count(automations.assignment_automation_id) as count_automations
    from {{ ref('stg_deel_engage__assignment_automations') }} as automations
        inner join {{ ref('stg_deel_engage__company_users') }} as company_users
            on automations.created_by_company_user_id = company_users.user_id
        inner join {{ ref('stg_deel_engage__companies') }} as companies
            on company_users.company_id = companies.company_id
    group by 1, 2
),

engage_invoices as (

    select
        organization_id,
        recorded_at::date as created_date,
        to_char(
            case
                when day(recorded_at) >= 25 and month(recorded_at) >= 4
                    then dateadd(month, 1, recorded_at)
                else recorded_at
            end, 'YYYY-MM'
        ) as invoice_month,
        max(total_active_worker_users_count) over (
            partition by organization_id, invoice_month
            order by recorded_at::date
            rows between unbounded preceding and current row
        ) as invoiced_users
    from {{ ref('stg_deel_public__hr_suite_active_user_snapshots') }}
    qualify row_number() over (
        partition by organization_id, recorded_at::date
        order by total_active_worker_users_count desc
    ) = 1

),

hr_suite_active_user_snapshots as (
    select
        active_user_snapshot.organization_id,
        active_user_snapshot.created_at::date as created_date,
        active_user_snapshot.total_active_worker_users_count
    from {{ ref('stg_deel_public__hr_suite_active_user_snapshots') }} as active_user_snapshot
    where active_user_snapshot.total_active_worker_users_count >= 0
),

order_form_seats as ( --- the number of seats purchased by the organization at the respective reporting date
    select
        order_form_seats.organization_id,
        order_form_seats.date::date as created_date,
        order_form_seats.total_seats
    from {{ ref('int_deel_engage_order_form_seats') }} as order_form_seats
),

pricing_history as (
    -- This CTE builds a full historical record ONLY for organizations in the changelog
    with all_changelog_states as (
        -- Get 'new' pricing states
        select
            t.created_at as effective_at,
            t.new_pricing:organization.id::int as organization_id,
            t.new_pricing:organization['pricing']['minimumSeats']::int as minimum_seats,
            bp.value:fee::decimal(10, 2) as pricing_plan_fee
        from {{ ref('stg_deel_pricing__pricing_changelogs') }} as t,
            lateral flatten(input => t.new_pricing:organization['pricing']['breakpoints']) as bp
        where t.new_pricing is not null and t.product in ('DEEL_ENGAGE')

        union distinct

        -- Get 'old' pricing states
        select
            t.old_pricing:createdAt as effective_at,
            t.old_pricing:organization.id::int as organization_id,
            t.old_pricing:organization['pricing']['minimumSeats']::int as minimum_seats,
            bp.value:fee::decimal(10, 2) as pricing_plan_fee
        from {{ ref('stg_deel_pricing__pricing_changelogs') }} as t,
            lateral flatten(input => t.old_pricing:organization['pricing']['breakpoints']) as bp
        where t.old_pricing is not null and t.product in ('DEEL_ENGAGE')
    )

    select
        organization_id,
        coalesce(minimum_seats, 0) as minimum_seats,
        pricing_plan_fee,
        effective_at::date as valid_from,
        coalesce(
            lead(effective_at, 1) over (partition by organization_id order by effective_at)::date,
            '9999-12-31'::date
        ) as valid_to
    from all_changelog_states
    where effective_at is not null
),

current_pricing as (
    -- Gets the current, single pricing state for ALL orgs to use as a fallback
    select
        organization_id,
        coalesce(minimum_seats, 0) as minimum_seats,
        pricing_plan_fee
    from {{ ref('int_pricing_applied') }}
    where product_type in ('DEEL_ENGAGE') and was_applied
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

product_daily_activation_status as (
    select
        organization_id,
        product,
        created_at::date as activity_date,
        max(status = 'activated') as had_activation_event,
        array_agg(status) within group (order by created_at desc)[0] as final_status_of_day
    from engage_event_data
    group by all
),

org_temporary_activation as (
    select
        organization_id,
        activity_date,
        max(
            coalesce(had_activation_event and final_status_of_day = 'deactivated', false)
        ) as had_temporary_activation_flag
    from product_daily_activation_status
    group by 1, 2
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
    group by 1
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
    group by 1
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
    group by 1
),

survey_product_usage as ( -- usage periods for learning product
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
    where product = 'deel_engage_surveys'
    group by 1
),


unified_product_usage as ( -- combining all product usage periods into a single table
    select * from performance_product_usage
    union all
    select * from career_product_usage
    union all
    select * from learning_product_usage
    union all
    select * from survey_product_usage
),

overall_engage_usage as ( -- finding the overall earliest activation and latest deactivation for each organization accross all products
    select
        organization_id,
        min(activation_date::date) as engage_activation_date,
        max(deactivation_date::date) as engage_deactivation_date
    from unified_product_usage
    group by 1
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

engage_survey_locf as ( -- last observation carried forward for surveys product
    select
        joined_data_spine.organization_id,
        joined_data_spine.reporting_date,
        engage_survey_data.status as engage_survey_status
    from joined_data_spine
        asof join (
            select *
            from engage_event_data
            where product = 'deel_engage_surveys'
        ) as engage_survey_data
            match_condition (joined_data_spine.reporting_date >= engage_survey_data.created_at)
            on joined_data_spine.organization_id = engage_survey_data.organization_id
),

deel_engage_assignments as (
    select
        a.organization_id,
        a.created_at::date as created_date,
        count(distinct a.assignment_id) as count_created_total_assignments,
        count(distinct case when a.assignment_type = 'career' then a.assignment_id end) as count_created_career_assignments,
        count(distinct case when a.assignment_type = 'goal' then a.assignment_id end) as count_created_goal_assignments,
        count(distinct case when a.assignment_type = 'journey' then a.assignment_id end) as count_created_journey_assignments,
        count(distinct case when a.assignment_type = 'survey' then a.assignment_id end) as count_created_survey_assignments,
        count(distinct case when a.assignment_type = 'review' then a.assignment_id end) as count_created_review_assignments,
        count(distinct case when a.assignment_type = 'learning_program' then a.assignment_id end) as count_created_learning_program_assignments
    from {{ ref('int_deel_engage_assignments') }} as a
    group by 1, 2
),

user_activity_daily as (
    select
        organization_id,
        reporting_date,

        -- user counts
        count(distinct case when action = 'career_path_created' then hris_organization_user_id end) as count_users_created_career_paths,
        count(distinct case when action = 'career_framework_created' then hris_organization_user_id end) as count_users_created_career_frameworks,
        count(distinct case when action = 'career_competency_created' then hris_organization_user_id end) as count_users_created_career_competencies,
        count(distinct case when action = 'career_level_resource_linked' then hris_organization_user_id end)
            as count_users_linked_career_level_resources,
        count(distinct case when action = 'ai_created_dev_plan' then hris_organization_user_id end) as count_users_created_ai_dev_plan,
        count(distinct case when action = 'ai_created_career_path' then hris_organization_user_id end)
            as count_users_requested_ai_created_career_paths,
        count(distinct case when action = 'career_development_plan_assigned' then hris_organization_user_id end)
            as count_users_assigned_career_development_plans,

        count(distinct case when action = 'learning_journey_created' then hris_organization_user_id end) as count_users_created_learning_journeys,
        count(distinct case when action = 'ai_created_learning_journey' then hris_organization_user_id end)
            as count_users_requested_ai_created_learning_journeys,

        count(distinct case when action = 'performance_feedback_cycle_published' then hris_organization_user_id end)
            as count_users_published_performance_feedback_cycles,
        count(distinct case when action = 'performance_goal_created' then hris_organization_user_id end) as count_users_created_goals,
        count(distinct case when action like 'performance_goal_%_updated' then hris_organization_user_id end)
            as count_users_updated_performance_goals,
        count(distinct case when action = 'performance_goal_progress_updated' then hris_organization_user_id end)
            as count_users_updated_goal_progress,
        count(distinct case when action = 'performance_goal_owners_updated' then hris_organization_user_id end) as count_users_updated_goal_owners,
        count(distinct case when action = 'performance_goal_goal_cycles_updated' then hris_organization_user_id end)
            as count_users_updated_goal_cycles,
        count(distinct case when action = 'performance_goal_status_updated' then hris_organization_user_id end) as count_users_updated_goal_status,
        count(distinct case when action = 'performance_goal_approval_status_updated' then hris_organization_user_id end)
            as count_users_updated_goal_approval_status,
        count(distinct case when action = 'performance_goal_due_date_updated' then hris_organization_user_id end)
            as count_users_updated_goal_due_date,
        count(distinct case when action = 'performance_goal_visibility_updated' then hris_organization_user_id end)
            as count_users_updated_goal_visibility,
        count(distinct case when action = 'performance_goal_tags_updated' then hris_organization_user_id end) as count_users_updated_goal_tags,
        count(distinct case when action = 'performance_goal_start_date_updated' then hris_organization_user_id end)
            as count_users_updated_goal_start_date,
        count(distinct case when action = 'performance_goal_type_updated' then hris_organization_user_id end) as count_users_updated_goal_type,
        count(distinct case when action = 'performance_goal_linked_urls_updated' then hris_organization_user_id end)
            as count_users_updated_goal_linked_urls,
        count(distinct case when action = 'performance_goal_commented' then hris_organization_user_id end) as count_users_comment_added_goals,
        count(distinct case when action = 'performance_goal_cycle_created' then hris_organization_user_id end) as count_users_created_goal_cycles,

        count(distinct case when action = 'feedback_approved' then hris_organization_user_id end) as count_users_approved_feedback,
        count(distinct case when action = 'feedback_reviewer_approved' then hris_organization_user_id end) as count_users_reviewer_approved_feedback,
        count(distinct case when action = 'feedback_reviewer_rejected' then hris_organization_user_id end) as count_users_reviewer_rejected_feedback,
        count(distinct case when action = 'feedback_shared' then hris_organization_user_id end) as count_users_shared_feedback,
        count(distinct case when action = 'feedback_peer_nominated' then hris_organization_user_id end) as count_users_peer_nominated_feedback,
        count(distinct case when action = 'feedback_submitted' then hris_organization_user_id end) as count_users_submitted_feedback,

        count(distinct case when action = 'survey_created' then hris_organization_user_id end) as count_users_created_surveys,
        count(distinct case when action = 'survey_created_with_description' then hris_organization_user_id end)
            as count_users_created_surveys_with_descriptions,
        count(distinct case when action = 'survey_created_with_attachment' then hris_organization_user_id end)
            as count_users_created_surveys_with_attachment,

        count(distinct case when action = 'assignment_created_career' then hris_organization_user_id end) as count_users_created_career_assignments,
        count(distinct case when action = 'assignment_created_goal' then hris_organization_user_id end) as count_users_created_goal_assignments,
        count(distinct case when action = 'assignment_created_journey' then hris_organization_user_id end) as count_users_created_journey_assignments,
        count(distinct case when action = 'assignment_created_survey' then hris_organization_user_id end) as count_users_created_survey_assignments,
        count(distinct case when action = 'assignment_created_review' then hris_organization_user_id end) as count_users_created_review_assignments,
        count(distinct case when action = 'assignment_created_learning_program' then hris_organization_user_id end)
            as count_users_created_learning_program_assignments,
        count(distinct case when action like 'assignment_created_%' then hris_organization_user_id end) as count_users_created_assignments,

        count(distinct case when action = 'assignment_assignee_career' then hris_organization_user_id end) as count_assignees_career_assignments,
        count(distinct case when action = 'assignment_assignee_goal' then hris_organization_user_id end) as count_assignees_goal_assignments,
        count(distinct case when action = 'assignment_assignee_journey' then hris_organization_user_id end) as count_assignees_journey_assignments,
        count(distinct case when action = 'assignment_assignee_survey' then hris_organization_user_id end) as count_assignees_survey_assignments,
        count(distinct case when action = 'assignment_assignee_review' then hris_organization_user_id end) as count_assignees_review_assignments,
        count(distinct case when action = 'assignment_assignee_learning_program' then hris_organization_user_id end)
            as count_assignees_learning_program_assignments,
        count(distinct case when action like 'assignment_assignee_%' then hris_organization_user_id end) as count_assignees_assignments,

        count(distinct case when action = 'assignment_completed_journey' then hris_organization_user_id end)
            as count_users_completed_journey_assignments,
        count(distinct case when action = 'assignment_completed_learning_program' then hris_organization_user_id end)
            as count_users_completed_learning_program_assignments,
        count(distinct case when action = 'assignment_completed_goal' then hris_organization_user_id end) as count_users_completed_goal_assignments,
        count(distinct case when action = 'assignment_completed_review' then hris_organization_user_id end)
            as count_users_completed_review_assignments,
        count(distinct case when action = 'assignment_completed_survey' then hris_organization_user_id end)
            as count_users_completed_survey_assignments,
        count(distinct case when action like 'assignment_completed_%' then hris_organization_user_id end) as count_users_completed_assignments,

        -- action counts
        sum(case when action = 'career_path_created' then count_number_actions else 0 end) as count_career_paths,
        sum(case when action = 'career_framework_created' then count_number_actions else 0 end) as count_career_frameworks,
        sum(case when action = 'career_competency_created' then count_number_actions else 0 end) as count_career_competencies,
        sum(case when action = 'career_level_resource_linked' then count_number_actions else 0 end) as count_career_career_level_resources,
        sum(case when action = 'ai_created_dev_plan' then count_number_actions else 0 end) as count_ai_created_career_development_plan,
        sum(case when action = 'ai_created_career_path' then count_number_actions else 0 end) as count_ai_created_career_paths,
        sum(case when action = 'ai_created_competency' then count_number_actions else 0 end) as count_ai_created_career_competencies,
        sum(case when action = 'career_development_plan_assigned' then count_number_actions else 0 end) as count_career_development_plans,

        sum(case when action = 'learning_journey_created' then count_number_actions else 0 end) as count_learning_journeys,
        sum(case when action = 'ai_created_learning_journey' then count_number_actions else 0 end) as count_learning_journeys_ai_generated,

        sum(case when action = 'performance_feedback_cycle_published' then count_number_actions else 0 end) as count_performance_feedback_cycles,
        sum(case when action = 'performance_goal_created' then count_number_actions else 0 end) as count_performance_goals,
        sum(case when action like 'performance_goal_%_updated' then count_number_actions else 0 end) as count_performance_goals_updated,
        sum(case when action = 'performance_goal_progress_updated' then count_number_actions else 0 end) as count_performance_goal_progress_updates,
        sum(case when action = 'performance_goal_owners_updated' then count_number_actions else 0 end) as count_performance_goal_owners_updates,
        sum(case when action = 'performance_goal_goal_cycles_updated' then count_number_actions else 0 end) as count_performance_goal_cycles_updates,
        sum(case when action = 'performance_goal_status_updated' then count_number_actions else 0 end) as count_performance_goal_status_updates,
        sum(case when action = 'performance_goal_approval_status_updated' then count_number_actions else 0 end)
            as count_performance_goal_approval_status_updates,
        sum(case when action = 'performance_goal_due_date_updated' then count_number_actions else 0 end) as count_performance_goal_due_date_updates,
        sum(case when action = 'performance_goal_visibility_updated' then count_number_actions else 0 end)
            as count_performance_goal_visibility_updates,
        sum(case when action = 'performance_goal_tags_updated' then count_number_actions else 0 end) as count_performance_goal_tags_updates,
        sum(case when action = 'performance_goal_start_date_updated' then count_number_actions else 0 end)
            as count_performance_goal_start_date_updates,
        sum(case when action = 'performance_goal_type_updated' then count_number_actions else 0 end) as count_performance_goal_type_updates,
        sum(case when action = 'performance_goal_linked_urls_updated' then count_number_actions else 0 end)
            as count_performance_goal_linked_urls_updates,
        sum(case when action = 'performance_goal_commented' then count_number_actions else 0 end) as count_performance_goal_comments,
        sum(case when action = 'performance_goal_cycle_created' then count_number_actions else 0 end) as count_performance_goal_cycles,

        sum(case when action = 'feedback_approved' then count_number_actions else 0 end) as count_feedback_approvals,
        sum(case when action = 'feedback_reviewer_approved' then count_number_actions else 0 end) as count_feedback_reviewer_approvals,
        sum(case when action = 'feedback_reviewer_rejected' then count_number_actions else 0 end) as count_feedback_reviewer_rejections,
        sum(case when action = 'feedback_shared' then count_number_actions else 0 end) as count_feedback_shared,
        sum(case when action = 'feedback_peer_nominated' then count_number_actions else 0 end) as count_feedback_peer_nominations,
        sum(case when action = 'feedback_submitted' then count_number_actions else 0 end) as count_feedback_submissions,

        sum(case when action = 'survey_created' then count_number_actions else 0 end) as count_surveys,
        sum(case when action = 'survey_created_with_description' then count_number_actions else 0 end) as count_surveys_with_descriptions,
        sum(case when action = 'survey_created_with_attachment' then count_number_actions else 0 end) as count_surveys_with_attachments,

        sum(case when action = 'assignment_completed_journey' then count_number_actions else 0 end) as count_journey_completions,
        sum(case when action = 'assignment_completed_learning_program' then count_number_actions else 0 end) as count_learning_program_completions,
        sum(case when action = 'assignment_completed_goal' then count_number_actions else 0 end) as count_goal_completions,
        sum(case when action = 'assignment_completed_review' then count_number_actions else 0 end) as count_review_completions,
        sum(case when action = 'assignment_completed_survey' then count_number_actions else 0 end) as count_survey_completions,
        sum(case when action like 'assignment_completed_%' then count_number_actions else 0 end) as count_assignments_completed,
        sum(case when action = 'tag_assigned' then count_number_actions else 0 end) as count_assigned_tags,

        -- product-level active user counts
        count(distinct case when action in (
            'career_path_created',
            'career_framework_created',
            'career_competency_created',
            'career_level_resource_linked',
            'ai_created_dev_plan',
            'ai_created_career_path',
            'ai_created_competency',
            'career_development_plan_assigned',
            'assignment_created_career'

        ) then hris_organization_user_id end) as count_active_users_career,

        count(distinct case when action in (
            'learning_journey_created',
            'ai_created_learning_journey',
            'assignment_created_journey',
            'assignment_assignee_journey',
            'assignment_completed_journey',
            'assignment_created_learning_program',
            'assignment_completed_learning_program'
        ) then hris_organization_user_id end) as count_active_users_learning,

        count(distinct case when action in (
            'performance_feedback_cycle_published',
            'performance_goal_created',
            'performance_goal_linked_urls_added',
            'performance_goal_commented',
            'performance_goal_cycle_created',
            'feedback_approved',
            'feedback_reviewer_approved',
            'feedback_reviewer_rejected',
            'feedback_shared',
            'feedback_peer_nominated',
            'feedback_submitted',
            'assignment_created_goal',
            'assignment_completed_goal',
            'assignment_created_review',
            'assignment_completed_review'
        ) or action like 'performance_goal_%_updated' then hris_organization_user_id end) as count_active_users_performance,

        count(distinct case when action in (
            'survey_created',
            'survey_created_with_description',
            'survey_created_with_attachment',
            'assignment_created_survey',
            'assignment_completed_survey'
        ) then hris_organization_user_id end) as count_active_users_surveys,

        -- total engage active users
        count(distinct case when action not like 'assignment_assignee%' then hris_organization_user_id end) as count_active_users_engage

    from {{ ref('int_deel_engage_user_activity_daily') }}
    group by all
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
        coalesce(engage_survey_locf.engage_survey_status, 'not_yet_activated') as engage_survey_status,
        -- to determine if deel engage is enabled
        -- A OR B OR C OR D = true
        -- NOT A AND NOT B AND NOT C AND NOT D = false
        -- not yet activated is considered as false
        case
            when
                coalesce(engage_performance_locf.engage_performance_status, 'not_yet_activated') = 'activated'
                or coalesce(engage_career_locf.engage_career_status, 'not_yet_activated') = 'activated'
                or coalesce(engage_learning_locf.engage_learning_status, 'not_yet_activated') = 'activated'
                or coalesce(engage_survey_locf.engage_survey_status, 'not_yet_activated') = 'activated'
                then true
            when
                coalesce(engage_performance_locf.engage_performance_status, 'not_yet_activated') = 'deactivated'
                and coalesce(engage_career_locf.engage_career_status, 'not_yet_activated') = 'deactivated'
                and coalesce(engage_learning_locf.engage_learning_status, 'not_yet_activated') = 'deactivated'
                and coalesce(engage_survey_locf.engage_survey_status, 'not_yet_activated') = 'deactivated'
                then false
            else false
        end as is_deel_engage_enabled,
        coalesce(org_temporary_activation.had_temporary_activation_flag, false) as had_deel_engage_temporary_activation,

        -- career
        coalesce(uad.count_career_paths, 0) as count_career_paths,
        coalesce(uad.count_users_created_career_paths, 0) as count_users_created_career_paths,
        coalesce(uad.count_ai_created_career_paths, 0) as count_ai_created_career_paths,
        coalesce(uad.count_users_requested_ai_created_career_paths, 0)
            as count_users_requested_ai_created_career_paths,
        coalesce(uad.count_career_frameworks, 0) as count_career_frameworks,
        coalesce(uad.count_users_created_career_frameworks, 0) as count_users_created_career_frameworks,
        coalesce(uad.count_career_competencies, 0) as count_career_competencies,
        coalesce(uad.count_users_created_career_competencies, 0) as count_users_created_career_competencies,
        coalesce(uad.count_career_career_level_resources, 0) as count_career_career_level_resources,
        coalesce(uad.count_ai_created_career_development_plan, 0) as count_ai_created_career_development_plan,
        coalesce(uad.count_ai_created_career_competencies, 0) as count_ai_created_career_competencies,
        coalesce(uad.count_career_development_plans, 0) as count_career_development_plans,
        coalesce(uad.count_users_assigned_career_development_plans, 0) as count_users_assigned_career_development_plans,

        -- learning
        coalesce(uad.count_learning_journeys, 0) as count_learning_journeys,
        coalesce(uad.count_learning_journeys_ai_generated, 0) as count_learning_journeys_ai_generated,
        coalesce(uad.count_users_created_learning_journeys, 0) as count_users_created_learning_journeys,
        coalesce(uad.count_users_requested_ai_created_learning_journeys, 0) as count_users_requested_ai_created_learning_journeys,

        -- performance
        coalesce(uad.count_performance_feedback_cycles, 0) as count_performance_feedback_cycles,
        coalesce(uad.count_performance_goals, 0) as count_performance_goals,
        coalesce(uad.count_performance_goals_updated, 0) as count_performance_goals_updated,
        coalesce(uad.count_performance_goal_progress_updates, 0) as count_performance_goal_progress_updates,
        coalesce(uad.count_performance_goal_owners_updates, 0) as count_performance_goal_owners_updates,
        coalesce(uad.count_performance_goal_cycles_updates, 0) as count_performance_goal_cycles_updates,
        coalesce(uad.count_performance_goal_status_updates, 0) as count_performance_goal_status_updates,
        coalesce(uad.count_performance_goal_approval_status_updates, 0) as count_performance_goal_approval_status_updates,
        coalesce(uad.count_performance_goal_due_date_updates, 0) as count_performance_goal_due_date_updates,
        coalesce(uad.count_performance_goal_visibility_updates, 0) as count_performance_goal_visibility_updates,
        coalesce(uad.count_performance_goal_tags_updates, 0) as count_performance_goal_tags_updates,
        coalesce(uad.count_performance_goal_start_date_updates, 0) as count_performance_goal_start_date_updates,
        coalesce(uad.count_performance_goal_type_updates, 0) as count_performance_goal_type_updates,
        coalesce(uad.count_performance_goal_linked_urls_updates, 0) as count_performance_goal_linked_urls_updates,
        coalesce(uad.count_performance_goal_comments, 0) as count_performance_goal_comments,
        coalesce(uad.count_performance_goal_cycles, 0) as count_performance_goal_cycles,
        coalesce(uad.count_users_created_goals, 0) as count_users_created_goals,
        coalesce(uad.count_users_updated_performance_goals, 0) as count_users_updated_performance_goals,
        coalesce(uad.count_users_updated_goal_progress, 0) as count_users_updated_goal_progress,
        coalesce(uad.count_users_updated_goal_owners, 0) as count_users_updated_goal_owners,
        coalesce(uad.count_users_updated_goal_cycles, 0) as count_users_updated_goal_cycles,
        coalesce(uad.count_users_updated_goal_status, 0) as count_users_updated_goal_status,
        coalesce(uad.count_users_updated_goal_approval_status, 0) as count_users_updated_goal_approval_status,
        coalesce(uad.count_users_updated_goal_due_date, 0) as count_users_updated_goal_due_date,
        coalesce(uad.count_users_updated_goal_visibility, 0) as count_users_updated_goal_visibility,
        coalesce(uad.count_users_updated_goal_tags, 0) as count_users_updated_goal_tags,
        coalesce(uad.count_users_updated_goal_start_date, 0) as count_users_updated_goal_start_date,
        coalesce(uad.count_users_updated_goal_type, 0) as count_users_updated_goal_type,
        coalesce(uad.count_users_updated_goal_linked_urls, 0) as count_users_updated_goal_linked_urls,
        coalesce(uad.count_users_comment_added_goals, 0) as count_users_comment_added_goals,
        coalesce(uad.count_users_created_goal_cycles, 0) as count_users_created_goal_cycles,

        -- surveys
        coalesce(uad.count_surveys, 0) as count_surveys,
        coalesce(uad.count_surveys_with_descriptions, 0) as count_surveys_with_descriptions,
        coalesce(uad.count_surveys_with_attachments, 0) as count_surveys_with_attachments,
        coalesce(uad.count_users_created_surveys, 0) as count_users_created_surveys,

        -- reviews
        coalesce(uad.count_users_approved_feedback, 0) as count_users_approved_feedback,
        coalesce(uad.count_users_reviewer_approved_feedback, 0) as count_users_reviewer_approved_feedback,
        coalesce(uad.count_users_reviewer_rejected_feedback, 0) as count_users_reviewer_rejected_feedback,
        coalesce(uad.count_users_shared_feedback, 0) as count_users_shared_feedback,
        coalesce(uad.count_users_peer_nominated_feedback, 0) as count_users_peer_nominated_feedback,
        coalesce(uad.count_users_submitted_feedback, 0) as count_users_submitted_feedback,


        -- assignments
        -- created
        coalesce(deel_engage_assignments.count_created_total_assignments, 0) as count_created_total_assignments,
        coalesce(deel_engage_assignments.count_created_career_assignments, 0) as count_created_career_assignments,
        coalesce(deel_engage_assignments.count_created_goal_assignments, 0) as count_created_goal_assignments,
        coalesce(deel_engage_assignments.count_created_journey_assignments, 0) as count_created_journey_assignments,
        coalesce(deel_engage_assignments.count_created_survey_assignments, 0) as count_created_survey_assignments,
        coalesce(deel_engage_assignments.count_created_review_assignments, 0) as count_created_review_assignments,
        coalesce(deel_engage_assignments.count_created_learning_program_assignments, 0) as count_created_learning_program_assignments,

        -- completed
        coalesce(uad.count_journey_completions, 0) as count_journey_completions,
        coalesce(uad.count_learning_program_completions, 0) as count_learning_program_completions,
        coalesce(uad.count_goal_completions, 0) as count_goal_completions,
        coalesce(uad.count_review_completions, 0) as count_review_completions,
        coalesce(uad.count_survey_completions, 0) as count_survey_completions,
        coalesce(uad.count_assignments_completed, 0) as count_assignments_completed,

        -- user counts
        coalesce(uad.count_users_created_career_assignments, 0) as count_users_created_career_assignments,
        coalesce(uad.count_users_created_goal_assignments, 0) as count_users_created_goal_assignments,
        coalesce(uad.count_users_created_journey_assignments, 0) as count_users_created_journey_assignments,
        coalesce(uad.count_users_created_survey_assignments, 0) as count_users_created_survey_assignments,
        coalesce(uad.count_users_created_review_assignments, 0) as count_users_created_review_assignments,
        coalesce(uad.count_users_created_learning_program_assignments, 0) as count_users_created_learning_program_assignments,
        coalesce(uad.count_users_created_assignments, 0) as count_users_created_assignments,

        coalesce(uad.count_assignees_career_assignments, 0) as count_assignees_career_assignments,
        coalesce(uad.count_assignees_goal_assignments, 0) as count_assignees_goal_assignments,
        coalesce(uad.count_assignees_journey_assignments, 0) as count_assignees_journey_assignments,
        coalesce(uad.count_assignees_survey_assignments, 0) as count_assignees_survey_assignments,
        coalesce(uad.count_assignees_review_assignments, 0) as count_assignees_review_assignments,
        coalesce(uad.count_assignees_learning_program_assignments, 0) as count_assignees_learning_program_assignments,
        coalesce(uad.count_assignees_assignments, 0) as count_assignees_assignments,

        coalesce(uad.count_users_completed_journey_assignments, 0) as count_users_completed_journey_assignments,
        coalesce(uad.count_users_completed_learning_program_assignments, 0) as count_users_completed_learning_program_assignments,
        coalesce(uad.count_users_completed_goal_assignments, 0) as count_users_completed_goal_assignments,
        coalesce(uad.count_users_completed_review_assignments, 0) as count_users_completed_review_assignments,
        coalesce(uad.count_users_completed_survey_assignments, 0) as count_users_completed_survey_assignments,
        coalesce(uad.count_users_completed_assignments, 0) as count_users_completed_assignments,

        -- tags
        coalesce(uad.count_assigned_tags, 0) as count_assigned_tags,

        -- engage active user counts
        coalesce(uad.count_active_users_engage, 0) as count_active_users_engage,
        coalesce(uad.count_active_users_career, 0) as count_active_users_career,
        coalesce(uad.count_active_users_learning, 0) as count_active_users_learning,
        coalesce(uad.count_active_users_performance, 0) as count_active_users_performance,
        coalesce(uad.count_active_users_surveys, 0) as count_active_users_surveys,

        -- misc
        coalesce(hr_suite_active_user_snapshots.total_active_worker_users_count, 0) as total_active_worker_users_count,
        coalesce(order_form_seats.total_seats, 0) as total_seats,
        coalesce(pricing_history.pricing_plan_fee, current_pricing.pricing_plan_fee) as pricing_plan_fee,
        coalesce(pricing_history.minimum_seats, current_pricing.minimum_seats) as minimum_seats,
        ei.invoice_month,
        case
            when ei.invoiced_users >= coalesce(pricing_history.minimum_seats, current_pricing.minimum_seats)
                then ei.invoiced_users
            else coalesce(pricing_history.minimum_seats, current_pricing.minimum_seats)
        end as invoiced_users,
        coalesce(deel_engage_automations.count_automations, 0) as count_automations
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
        left join engage_survey_locf
            on
                joined_data_spine.reporting_date = engage_survey_locf.reporting_date
                and joined_data_spine.organization_id = engage_survey_locf.organization_id
        left join deel_engage_assignments
            on
                joined_data_spine.reporting_date = deel_engage_assignments.created_date
                and joined_data_spine.organization_id = deel_engage_assignments.organization_id
        left join hr_suite_active_user_snapshots
            on
                joined_data_spine.reporting_date = hr_suite_active_user_snapshots.created_date
                and joined_data_spine.organization_id = hr_suite_active_user_snapshots.organization_id
        left join order_form_seats
            on
                joined_data_spine.reporting_date = order_form_seats.created_date
                and joined_data_spine.organization_id = order_form_seats.organization_id
        left join pricing_history
            on
                joined_data_spine.organization_id = pricing_history.organization_id
                and joined_data_spine.reporting_date >= pricing_history.valid_from
                and joined_data_spine.reporting_date < pricing_history.valid_to
        left join current_pricing
            on joined_data_spine.organization_id = current_pricing.organization_id
        left join deel_engage_automations
            on
                joined_data_spine.reporting_date = deel_engage_automations.created_date
                and joined_data_spine.organization_id = deel_engage_automations.organization_id
        left join engage_invoices as ei
            on
                joined_data_spine.reporting_date = ei.created_date
                and joined_data_spine.organization_id = ei.organization_id
        left join user_activity_daily as uad
            on
                joined_data_spine.reporting_date = uad.reporting_date
                and joined_data_spine.organization_id = uad.organization_id
        left join org_temporary_activation
            on
                joined_data_spine.reporting_date = org_temporary_activation.activity_date
                and joined_data_spine.organization_id = org_temporary_activation.organization_id
)


select * from final
