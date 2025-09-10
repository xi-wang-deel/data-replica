-- int_deel_engage_user_activity_daily

{{
  config(
    materialized = 'table',
    unique_key = ['unique_key'],
    tags = ['daily', 'engage'],
    schema = 'engage'
  )
}}

with organization_users as (
    select
        hris_organization_user_id,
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

-- CAREER METRICS     
deel_engage_career_paths as (
    select
        rc.organization_id,
        rc.created_at::date as reporting_date,
        rc.created_by_hris_organization_user_id::varchar as hris_organization_user_id,
        'career_path_created' as action,
        count(distinct rc.role_card_id) as count_number_actions
    from {{ ref('stg_deel_hr_suite__role_cards') }} as rc
    group by all
),

deel_engage_career_frameworks as (
    select
        rg.organization_id,
        rg.created_at::date as reporting_date,
        rg.created_by_hris_organization_user_id::varchar as hris_organization_user_id,
        'career_framework_created' as action,
        count(distinct rg.role_card_group_id) as count_number_actions
    from {{ ref('stg_deel_hr_suite__role_card_groups') }} as rg
    group by all
),

deel_engage_career_competencies as (
    select
        rc.organization_id,
        rcc.created_at::date as reporting_date,
        c.created_by_hris_organization_user_id::varchar as hris_organization_user_id,
        'career_competency_created' as action,
        count(distinct rcc.competency_id) as count_number_actions
    from {{ ref('stg_deel_hr_suite__role_card_competencies') }} as rcc
        inner join {{ ref('stg_deel_hr_suite__role_cards') }} as rc
            on rcc.role_card_id = rc.role_card_id
        inner join {{ ref('stg_deel_hr_suite__competencies') }} as c
            on rcc.competency_id = c.competency_id
    group by all
),

deel_engage_career_career_level_resources as (
    select
        co.deel_organization_id as organization_id,
        lr.created_at::date as reporting_date,
        lr.created_by_company_user_id::varchar as hris_organization_user_id,
        'career_level_resource_linked' as action,
        count(distinct lr.linkable_id) as count_number_actions
    from {{ ref('stg_deel_engage__linked_resources') }} as lr
        inner join {{ ref('stg_deel_engage__role_card_levels') }} as rcl
            on
                lr.linkable_id = rcl.role_card_level_id
                and lr.linkable_type = 'role_card_level'
        inner join {{ ref('stg_deel_engage__companies') }} as co
            on lr.company_id = co.company_id
    group by all
),

deel_engage_career_ai_generated_career_development_plan as (
    select
        acr.organization_id,
        ac.created_at::date as reporting_date,
        acr.requested_by_hris_organization_user_id::varchar as hris_organization_user_id,
        'ai_created_dev_plan' as action,
        count(distinct ac.ai_creation_id) as count_number_actions
    from {{ ref('stg_deel_hr_suite__ai_creations') }} as ac
        inner join {{ ref('stg_deel_hr_suite__ai_creation_requests') }} as acr
            on ac.ai_creation_request_id = acr.ai_creation_request_id
    where
        ac.ai_creatable_type = 'DEVELOPMENT_PLAN_TEMPLATE'
        and ac.status_slug = 'COMPLETED'
    group by all
),

deel_engage_career_ai_generated_career_paths as (
    select
        acr.organization_id,
        ac.created_at::date as reporting_date,
        acr.requested_by_hris_organization_user_id::varchar as hris_organization_user_id,
        'ai_created_career_path' as action,
        count(distinct ac.ai_creation_id) as count_number_actions
    from {{ ref('stg_deel_hr_suite__ai_creations') }} as ac
        inner join {{ ref('stg_deel_hr_suite__ai_creation_requests') }} as acr
            on ac.ai_creation_request_id = acr.ai_creation_request_id
    where
        ac.ai_creatable_type = 'ROLE_CARD'
        and ac.status_slug = 'COMPLETED'
    group by all
),

deel_engage_career_ai_generated_career_competency as (
    select
        acr.organization_id,
        acr.created_at::date as reporting_date,
        acr.requested_by_hris_organization_user_id::varchar as hris_organization_user_id,
        'ai_created_competency' as action,
        count(distinct ac.ai_creation_id) as count_number_actions
    from {{ ref('stg_deel_hr_suite__ai_creations') }} as ac
        inner join {{ ref('stg_deel_hr_suite__ai_creation_requests') }} as acr
            on ac.ai_creation_request_id = acr.ai_creation_request_id
    where
        ac.ai_creatable_type = 'COMPETENCY'
        and ac.status_slug = 'COMPLETED'
    group by all
),

deel_engage_career_development_plans as (
    select
        dp.organization_id,
        dp.created_at::date as reporting_date,
        dp.assigned_by_hris_organization_user_id::varchar as hris_organization_user_id,
        'career_development_plan_assigned' as action,
        count(distinct dp.development_plan_id) as count_number_actions
    from {{ ref('stg_deel_hr_suite__hris_organization_user_development_plans') }} as dp
    group by all
),

career_actions_union as (
    select * from deel_engage_career_paths
    union all
    select * from deel_engage_career_frameworks
    union all
    select * from deel_engage_career_competencies
    union all
    select * from deel_engage_career_career_level_resources
    union all
    select * from deel_engage_career_ai_generated_career_development_plan
    union all
    select * from deel_engage_career_ai_generated_career_paths
    union all
    select * from deel_engage_career_ai_generated_career_competency
    union all
    select * from deel_engage_career_development_plans
),

-- LEARNING METRICS
deel_engage_learning_journeys as (
    select
        lj.organization_id,
        lj.journey_published_at::date as reporting_date,
        lj.created_by_hris_organization_user_id::varchar as hris_organization_user_id,
        'learning_journey_created' as action,
        count(distinct lj.journey_id) as count_number_actions
    from {{ ref('int_deel_engage_journey_structure') }} as lj
    group by all
),

deel_engage_learning_ai_generated_learning_journeys as (
    select
        ai_creation_req.organization_id,
        ai_creation.created_at::date as reporting_date,
        ai_creation_req.requested_by_hris_organization_user_id::varchar as hris_organization_user_id,
        'ai_created_learning_journey' as action,
        count(ai_creation.ai_creation_id) as count_number_actions
    from {{ ref('stg_deel_hr_suite__ai_creations') }} as ai_creation
        inner join {{ ref('stg_deel_hr_suite__ai_creation_requests') }} as ai_creation_req
            on
                ai_creation.ai_creation_request_id = ai_creation_req.ai_creation_request_id
                and ai_creation.ai_creatable_type = 'JOURNEY'
                and ai_creation.status_slug = 'COMPLETED'
    group by all
),

learning_actions_union as (
    select * from deel_engage_learning_journeys
    union all
    select * from deel_engage_learning_ai_generated_learning_journeys
),

-- PERFORMANCE METRICS
goals_event as (
    select
        g.organization_id,
        g.created_at::date as reporting_date,
        g.created_by_hris_organization_user_id::varchar as hris_organization_user_id,
        count(distinct g.goal_id) as count_number_actions
    from {{ ref('stg_deel_hr_suite__goals') }} as g
    where g.created_by_hris_organization_user_id is not null
    group by all
),

goal_created_logs as (
    select
        al.organization_id,
        al.created_at::date as reporting_date,
        al.created_by_hris_organization_user_id::varchar as hris_organization_user_id,
        count(distinct al.activity_logs_id) as count_number_actions
    from {{ ref('stg_deel_hr_suite__activity_logs') }} as al
    where
        al.subject_type_slug = 'goal'
        and al.activity_type_slug = 'goal_create'
        and al.created_by_hris_organization_user_id is not null
    group by all
),

goal_created_user_actions as (

    -- Before April 4 → use goals_event
    select
        g.organization_id,
        g.reporting_date,
        g.hris_organization_user_id,
        'performance_goal_created' as action,
        g.count_number_actions
    from goals_event as g
    where g.reporting_date < date('2025-04-04')

    union all

    -- From April 4 onward → use activity logs
    select
        l.organization_id,
        l.reporting_date,
        l.hris_organization_user_id,
        'performance_goal_created' as action,
        l.count_number_actions
    from goal_created_logs as l
    where l.reporting_date >= date('2025-04-04') -- activity logs table starts
),

goal_cycles as (
    select
        gc.organization_id,
        gc.created_at::date as reporting_date,
        gc.created_by_hris_organization_user_id::varchar as hris_organization_user_id,
        'performance_goal_cycle_created' as action,
        count(distinct gc.goal_cycle_id) as count_number_actions
    from {{ ref('stg_deel_hr_suite__goal_cycles') }} as gc
    where gc.created_by_hris_organization_user_id is not null
    group by all
),

deel_engage_performance_published_feedback_cycles as (
    select
        f.organization_id,
        f.published_at::date as reporting_date,
        f.published_by_hris_organization_user_id::varchar as hris_organization_user_id,
        'performance_feedback_cycle_published' as action,
        count(distinct f.review_cycle_id) as count_number_actions
    from {{ ref('stg_deel_hr_suite__review_cycles') }} as f
    group by all
),

deel_engage_performance_goal_activities as (
    select
        al.organization_id,
        al.created_at::date as reporting_date,
        al.created_by_hris_organization_user_id::varchar as hris_organization_user_id,
        case
            when al.activity_type_slug = 'goal_linked_urls_update' then 'performance_goal_linked_urls_added'
            when al.activity_type_slug like 'goal_comment_%' then 'performance_goal_commented'
            else 'performance_goal_updated'
        end as action,
        count(distinct al.activity_logs_id) as count_number_actions
    from {{ ref('stg_deel_hr_suite__activity_logs') }} as al
    where
        al.subject_type_slug = 'goal'
        and al.created_by_hris_organization_user_id is not null
        -- This WHERE clause is now the single source of truth for the logic
        and (
            al.activity_type_slug like 'goal_comment_%'
            or al.activity_type_slug = 'goal_linked_urls_update'
            or al.activity_type_slug in (
                'goal_progress_update',
                'goal_owners_update',
                'goal_goal_cycles_update',
                'goal_status_update',
                'goal_approval_status_update',
                'goal_due_date_update',
                'goal_visibility_update',
                'goal_tags_update',
                'goal_start_date_update',
                'goal_type_update'
            )
        )
    group by all
),

feedback_base as (
    select
        feedback_id,
        approved_at,
        approved_by_hris_organization_user_id,
        approved_by_reviewer_hris_organization_user_at,
        rejected_by_reviewer_hris_organization_user_at,
        shared_at,
        shared_by_hris_organization_user_id,
        submitted_at,
        reviewer_hris_organization_user_id,
        created_at,
        created_by_hris_organization_user_id,
        type_slug
    from {{ ref('stg_deel_hr_suite__feedbacks') }}
),

unioned_feedback_actions as (
    -- Approvals
    select
        approved_at::date as reporting_date,
        'feedback_approved' as action,
        approved_by_hris_organization_user_id::varchar as hris_organization_user_id,
        feedback_id
    from feedback_base
    where approved_at is not null and approved_by_hris_organization_user_id is not null

    union all

    -- Reviewer Approvals
    select
        approved_by_reviewer_hris_organization_user_at::date as reporting_date,
        'feedback_reviewer_approved' as action,
        reviewer_hris_organization_user_id::varchar as hris_organization_user_id,
        feedback_id
    from feedback_base
    where approved_by_reviewer_hris_organization_user_at is not null and reviewer_hris_organization_user_id is not null

    union all

    -- Reviewer Rejections
    select
        rejected_by_reviewer_hris_organization_user_at::date as reporting_date,
        'feedback_reviewer_rejected' as action,
        reviewer_hris_organization_user_id::varchar as hris_organization_user_id,
        feedback_id
    from feedback_base
    where rejected_by_reviewer_hris_organization_user_at is not null and reviewer_hris_organization_user_id is not null

    union all

    -- Sharing
    select
        shared_at::date as reporting_date,
        'feedback_shared' as action,
        shared_by_hris_organization_user_id::varchar as hris_organization_user_id,
        feedback_id
    from feedback_base
    where shared_at is not null and shared_by_hris_organization_user_id is not null

    union all

    -- Peer Nominations
    select
        created_at::date as reporting_date,
        'feedback_peer_nominated' as action,
        created_by_hris_organization_user_id::varchar as hris_organization_user_id,
        feedback_id
    from feedback_base
    where created_at is not null and created_by_hris_organization_user_id is not null

    union all

    -- Submissions
    select
        submitted_at::date as reporting_date,
        'feedback_submitted' as action,
        reviewer_hris_organization_user_id::varchar as hris_organization_user_id,
        feedback_id
    from feedback_base
    where submitted_at is not null and reviewer_hris_organization_user_id is not null
),

feedback_user_actions as (
    select
        ou.organization_id,
        ufa.reporting_date,
        ufa.hris_organization_user_id,
        ufa.action,
        count(distinct ufa.feedback_id) as count_number_actions
    from unioned_feedback_actions as ufa
        inner join organization_users as ou
            on ufa.hris_organization_user_id = ou.hris_organization_user_id
    group by all
),

performance_actions_union as (
    select * from deel_engage_performance_published_feedback_cycles
    union all
    select * from deel_engage_performance_goal_activities
    union all
    select * from goal_created_user_actions
    union all
    select * from goal_cycles
    union all
    select * from feedback_user_actions

),

-- SURVEYS METRICS
surveys_with_attachments as (
    select survey_id
    from {{ ref('stg_deel_hr_suite__surveys') }} as surveys
    where
        exists (
            select 1
            from {{ ref('stg_deel_hr_suite__attachments') }} as attachments
            where
                surveys.survey_id = attachments.attachable_id
                and attachments.attachable_type = 'survey'
        )
),

surveys as (
    select
        s.organization_id,
        s.created_date as reporting_date,
        s.created_by_hris_organization_user_id::varchar as hris_organization_user_id,
        'survey_created' as action,
        count(distinct s.survey_id) as count_number_actions
    from {{ ref('stg_deel_hr_suite__surveys') }} as s
    group by all
),

surveys_with_description as (
    select
        s.organization_id,
        s.created_date as reporting_date,
        s.created_by_hris_organization_user_id::varchar as hris_organization_user_id,
        'survey_created_with_description' as action,
        count(distinct s.survey_id) as count_number_actions
    from {{ ref('stg_deel_hr_suite__surveys') }} as s
    where s.survey_description is not null
    group by all
),

surveys_with_attachments_action as (
    select
        s.organization_id,
        s.created_date as reporting_date,
        s.created_by_hris_organization_user_id::varchar as hris_organization_user_id,
        'survey_created_with_attachment' as action,
        count(distinct s.survey_id) as count_number_actions
    from {{ ref('stg_deel_hr_suite__surveys') }} as s
        inner join surveys_with_attachments as a
            on s.survey_id = a.survey_id
    group by all
),

survey_actions_union as (
    select * from surveys
    union all
    select * from surveys_with_description
    union all
    select * from surveys_with_attachments_action
),

-- ASSIGNMENTS METRICS

assignment_actions_union as (

    with base as (
        select
            a.organization_id,
            a.created_at::date as reporting_date,
            a.assignment_type,
            a.assignment_id,
            a.assigned_by_hris_organization_user_id::varchar as assigner_user_id,
            a.hris_organization_user_id::varchar as assignee_user_id
        from {{ ref('int_deel_engage_assignments') }} as a
    ),

    assigners as (
        select
            organization_id,
            reporting_date,
            assigner_user_id as hris_organization_user_id,
            case
                when assignment_type = 'career' then 'assignment_created_career'
                when assignment_type = 'goal' then 'assignment_created_goal'
                when assignment_type = 'journey' then 'assignment_created_journey'
                when assignment_type = 'survey' then 'assignment_created_survey'
                when assignment_type = 'review' then 'assignment_created_review'
                when assignment_type = 'learning_program' then 'assignment_created_learning_program'
                else 'assignment_created_other'
            end as action,
            count(distinct assignment_id) as count_number_actions
        from base
        where assigner_user_id is not null
        group by all
    ),

    assignees as (
        select
            organization_id,
            reporting_date,
            assignee_user_id as hris_organization_user_id,
            case
                when assignment_type = 'career' then 'assignment_assignee_career'
                when assignment_type = 'goal' then 'assignment_assignee_goal'
                when assignment_type = 'journey' then 'assignment_assignee_journey'
                when assignment_type = 'survey' then 'assignment_assignee_survey'
                when assignment_type = 'review' then 'assignment_assignee_review'
                when assignment_type = 'learning_program' then 'assignment_assignee_learning_program'
                else 'assignment_assignee_other'
            end as action,
            count(distinct assignment_id) as count_number_actions
        from base
        where assignee_user_id is not null
        group by all
    )

    select * from assigners
    union all
    select * from assignees
),

-- COMPLETION METRICS

assignment_completions_union as (

    with completion_assignments as (
        select
            user_organization_id as organization_id,
            updated_at::date as reporting_date,
            coalesce(completion_by_hris_organization_user_id, forced_completion_by_hris_organization_user_id) as hris_organization_user_id,
            case
                when lower(completable_type) = 'journey' then 'assignment_completed_journey'
                when lower(completable_type) = 'learningprogram' then 'assignment_completed_learning_program'
                when lower(completable_type) = 'reviewcycletask' then 'assignment_completed_review'
            end as action,
            count(distinct completion_id) as count_number_actions
        from {{ ref('int_deel_engage_completions') }}
        where
            percentage >= 100
            and lower(completable_type) in ('journey', 'learningprogram', 'reviewcycletask')
        group by all
    ),

    completion_goals as (
        select
            al.organization_id,
            al.created_at::date as reporting_date,
            al.created_by_hris_organization_user_id::varchar as hris_organization_user_id,
            'assignment_completed_goal' as action,
            count(distinct al.activity_logs_id) as count_number_actions
        from {{ ref('stg_deel_hr_suite__activity_logs') }} as al
        where
            al.subject_type_slug = 'goal'
            and lower(al.new_state:type::string) = 'percentage'
            and try_cast(al.new_state:value::string as number) >= 100
            and coalesce(try_cast(al.old_state:value::string as number), 0) != 100
        group by all
    ),

    completion_surveys as (
        select
            b.organization_id,
            a.submitted_date as reporting_date,
            a.submitted_by_hris_organization_user_id::varchar as hris_organization_user_id,
            'assignment_completed_survey' as action,
            count(distinct a.submission_id) as count_number_actions
        from {{ ref('stg_deel_hr_suite__survey_submissions') }} as a
            inner join {{ ref('stg_deel_hr_suite__surveys') }} as b
                on a.survey_id = b.survey_id
        group by all
    )

    select * from completion_assignments
    union all
    select * from completion_goals
    union all
    select * from completion_surveys


),

deel_engage_tags_assigned as (
    select
        t.organization_id,
        t.tag_assigned_at::date as reporting_date,
        t.created_by_hris_organization_user_id::varchar as hris_organization_user_id, -- User who created tag. User who assigned is not available in BE data.
        'tag_assigned' as action,
        count(distinct t.tagging_id) as count_number_actions
    from {{ ref('int_deel_engage_tags') }} as t
    group by all
),

actions_union as (
    select * from career_actions_union
    union all
    select * from learning_actions_union
    union all
    select * from performance_actions_union
    union all
    select * from survey_actions_union
    union all
    select * from assignment_actions_union
    union all
    select * from assignment_completions_union
    union all
    select * from deel_engage_tags_assigned
),

final as (
    select
        f.*,
        map.module
    from actions_union as f
        left join {{ ref('stg_deel_engage__key_actions') }} as map
            on f.action = map.action
    where
        f.organization_id not in (select distinct test_org_id from {{ ref('stg_test_organizations') }})
        and f.organization_id in (select pa.organization_id from product_activations as pa)

)

select
    {{ dbt_utils.generate_surrogate_key(['organization_id', 'reporting_date', 'hris_organization_user_id', 'action', 'module']) }} as unique_key,
    *
from final
