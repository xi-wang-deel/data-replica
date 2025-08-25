-- fact_deel_pmc_evaluations
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'marts',
    tags = ['people'],
    )
}}


{% set questions_map = {
    'self_above_and_beyond': [
        'I successfully delivered work outcomes over and above my scope of work.'
    ],
    'self_accountable': [
        'I successfully delivered the work I am accountable for (this may include, but is not limited to, assigned individual, team or department OKRs).'
    ],
    'self_choose_deel': [
        'I would choose to join Deel today in my current role.'
    ],
    'self_competency': [
        'I have reached a level of competency in my role to effectively develop others using my skills and experience.'
    ],
    'self_integrity': [
        'I act with integrity and genuine care when working and communicating with customers and teammates.'
    ],
    'self_managed_workload': [
        'I effectively managed my workload and set appropriate expectations on delivery of my work.'
    ],
    'self_positive_impact': [
        'I made a positive impact at Deel (among my peers, in my team, on our product, with our customers).'
    ],
    'self_positivity': [
        'I approach work with a balanced perspective and maintain positivity about my work.'
    ],
    'self_speed': [
        'I do not wait for tomorrow to do what could be done today and work at speed to deliver results for our customers and teammates.'
    ],
    'upward_action_oriented': [
        'My manager is action-oriented and effectively drives results.'
    ],
    'upward_actionable_feedback': [
        'My manager provides me regular, actionable feedback to help me improve.'
    ],
    'upward_choose_this_person': [
        'I would choose this person to be my manager today.'
    ],
    'upward_communicator': [
        'My manager is a good communicator and shares relevant information clearly and in a timely manner.'
    ],
    'upward_integrity': [
        'My manager acts with integrity and genuine care when working and communicating with customers and teammates.'
    ],
    'upward_listens_to_feedback': [
        'My manager listens to feedback and takes appropriate action.'
    ],
    'upward_positive_impact': [
        'My manager made a positive impact at Deel (amongst their peers, in our team, on our product, with our customers).'
    ],
    'upward_positivity': [
        'My manager approaches work with a balanced perspective and maintains positivity about their work.'
    ],
    'upward_speed': [
        'My manager does not wait for tomorrow to do what could be done today and works at speed to deliver results for our customers and teammates.'
    ],
    'downward_above_and_beyond': [
        'The team member successfully delivered work over and above their role and scope of work.',
        'This person successfully delivered work over and above their role and scope of work.'
    ],
    'downward_accountable': [
        'This person successfully delivered the work they are accountable for (this may include, but is not limited to, assigned individual, team or department OKRs).'
    ],
    'downward_choose_deel': [
        'I would choose this person to join my team today.'
    ],
    'downward_competency': [
        'This person has reached a level of competency in their role to effectively develop others using their skills and experience.'
    ],
    'downward_integrity': [
        'This person acts with integrity and genuine care when working and communicating with customers and teammates.'
    ],
    'downward_managed_workload': [
        'This person effectively managed their workload (this may include setting appropriate expectations for delivery of work).'
    ],
    'downward_positive_impact': [
        'This person made a positive impact at Deel (among their peers, in their team, on our product, with our customers).'
    ],
    'downward_positivity': [
        'This person approaches work with a balanced perspective and maintains positivity about their work.'
    ],
    'downward_speed': [
        'This person does not wait for tomorrow to do what could be done today and works at speed to deliver results for our customers and teammates.'
    ],
    'downward_award': [
        'I would significantly award this person for their performance contributions compared to their peers.'
    ],
    'downward_overall_performance': [
        "How would you rate the team member''s overall performance?",
        'How would you rate the team members overall performance?'
    ],
} %}

with review_cycle_info as (
    select
        review_cycle_id,
        title as review_cycle_title,
        description as review_cycle_description,
        starts_at as review_cycle_starts_at,
        published_at as review_cycle_published_at,
        created_by_hris_organization_user_id as review_cycle_created_by
    from {{ ref('stg_deel_hr_suite__review_cycles') }}
    where review_cycle_title ilike ('Q% 202% PMC Cycle')
),

user_table as (
    select
        ou.hris_profile_id,
        ou.hris_organization_user_id,
        ou.organization_id,
        e.worker_id
    from
        {{ ref('stg_deel_public__hris_organization_users') }} as ou
        left join {{ ref('dim_deel_employees_hris_cleaned') }} as e on ou.hris_profile_id = e.hris_profile_id
    where
        ou.organization_id = 3536
        and ou.hris_profile_id is not null
),

calibrated_scores as (
    select
        worker_id,
        case
            when cycle = 'Q1-2025' then 'Q1 2025 PMC Cycle'
            when cycle = 'Q2-2025' then 'Q2 2025 PMC Cycle'
        end as review_cycle_title,
        calibrated_score
    from {{ ref('stg_employees__pmc_calibration_scores') }}
),

answer_option_answers as (
    select
        aoa.answer_id,
        ao.label as selected_option_label,
        ao.value as selected_option_value,
        aoa.created_at as answer_created_at,
        aoa.calibration_for_id
    from {{ ref('stg_deel_hr_suite__answer_option_answers') }} as aoa
        inner join {{ ref('stg_deel_hr_suite__answer_options') }} as ao on aoa.answer_option_id = ao.answer_option_id
),

user_answers_with_options as (
    select
        ass.scopeable_id as feedback_id,
        a.form_submission_id,
        a.answer_id,
        a.hris_organization_user_id as user_id,
        a.question_id,
        a.calibrated_at,
        a.calibrated_by_hris_organization_user_id,
        q.text as question_text,
        regexp_replace(a.rich_text_answer, '<[^>]*>', '') as rich_text_answer,
        ao.selected_option_label,
        ao.selected_option_value,
        ao.answer_created_at,
        ao.calibration_for_id
    from {{ ref('stg_deel_hr_suite__answers') }} as a
        inner join {{ ref('stg_deel_hr_suite__answer_scopes') }} as ass
            on a.answer_id = ass.answer_id
        inner join {{ ref('stg_deel_hr_suite__questions') }} as q on a.question_id = q.question_id
        left join answer_option_answers as ao on a.answer_id = ao.answer_id
    where
        q.organization_id = 3536
    qualify row_number() over (partition by ass.scopeable_id, a.answer_id order by ao.answer_created_at desc) = 1
),

submitted_feedbacks as (
    select
        f.review_cycle_id,
        f.feedback_id,
        rc.review_cycle_title,
        f.reviewer_hris_organization_user_id as reviewer_id,
        f.reviewee_hris_organization_user_id as reviewee_id,
        f.type_slug as feedback_type,
        f.submitted_at as feedback_submitted_at,
        f.form_id,
        o.question_text,
        o.selected_option_value
    from {{ ref('stg_deel_hr_suite__feedbacks') }} as f
        inner join user_answers_with_options as o
            on f.feedback_id = o.feedback_id
        inner join review_cycle_info as rc
            on f.review_cycle_id = rc.review_cycle_id
    where
        f.submitted_at is not null
        and f.type_slug in ('auto_shared_feedback', 'self_shared_feedback')
)
,

base as (
    select
        review_cycle_id,
        review_cycle_title,
        reviewee_id,
        {% for label, q_list in questions_map.items() %}
            round(avg(case
                when trim(question_text) in (
                    {% for q in q_list %}
                        '{{ q }}'{% if not loop.last %}, {% endif %}
                    {% endfor %}
                ) then selected_option_value
            end), 2) as {{ label }}{% if not loop.last %}, {% endif %}
        {% endfor %}
    from submitted_feedbacks
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['b.review_cycle_id', 'ut.worker_id', 'b.reviewee_id']) }} as unique_key,
        b.review_cycle_id,
        b.review_cycle_title,
        ut.worker_id,
        b.reviewee_id,
        b.self_above_and_beyond::integer as self_above_and_beyond,
        b.self_accountable::integer as self_accountable,
        b.self_choose_deel::integer as self_choose_deel,
        b.self_competency::integer as self_competency,
        b.self_integrity::integer as self_integrity,
        b.self_managed_workload::integer as self_managed_workload,
        b.self_positive_impact::integer as self_positive_impact,
        b.self_positivity::integer as self_positivity,
        b.self_speed::integer as self_speed,
        b.upward_action_oriented,
        b.upward_actionable_feedback,
        b.upward_choose_this_person,
        b.upward_communicator,
        b.upward_integrity,
        b.upward_listens_to_feedback,
        b.upward_positive_impact,
        b.upward_positivity,
        b.upward_speed,
        b.downward_above_and_beyond::integer as downward_above_and_beyond,
        b.downward_accountable::integer as downward_accountable,
        b.downward_choose_deel::integer as downward_choose_deel,
        b.downward_competency::integer as downward_competency,
        b.downward_integrity::integer as downward_integrity,
        b.downward_managed_workload::integer as downward_managed_workload,
        b.downward_positive_impact::integer as downward_positive_impact,
        b.downward_positivity::integer as downward_positivity,
        b.downward_speed::integer as downward_speed,
        b.downward_award::integer as downward_award,
        b.downward_overall_performance::integer as downward_overall_performance,
        cs.calibrated_score,
        round(
            (
                coalesce(b.self_above_and_beyond, 0)
                + coalesce(b.self_accountable, 0)
                + coalesce(b.self_choose_deel, 0)
                + coalesce(b.self_competency, 0)
                + coalesce(b.self_integrity, 0)
                + coalesce(b.self_managed_workload, 0)
                + coalesce(b.self_positive_impact, 0)
                + coalesce(b.self_positivity, 0)
                + coalesce(b.self_speed, 0)
            ) / 9, 1
        ) as avg_self,
        round(
            (
                coalesce(b.upward_action_oriented, 0)
                + coalesce(b.upward_actionable_feedback, 0)
                + coalesce(b.upward_choose_this_person, 0)
                + coalesce(b.upward_communicator, 0)
                + coalesce(b.upward_integrity, 0)
                + coalesce(b.upward_listens_to_feedback, 0)
                + coalesce(b.upward_positive_impact, 0)
                + coalesce(b.upward_positivity, 0)
                + coalesce(b.upward_speed, 0)
            ) / 9, 1
        ) as avg_upward,
        round(
            (
                coalesce(b.downward_above_and_beyond, 0)
                + coalesce(b.downward_accountable, 0)
                + coalesce(b.downward_choose_deel, 0)
                + coalesce(b.downward_competency, 0)
                + coalesce(b.downward_integrity, 0)
                + coalesce(b.downward_managed_workload, 0)
                + coalesce(b.downward_positive_impact, 0)
                + coalesce(b.downward_positivity, 0)
                + coalesce(b.downward_speed, 0)
                + coalesce(b.downward_award, 0)
            ) / 10, 1
        ) as avg_downward
    from base as b
        left join user_table as ut
            on b.reviewee_id = ut.hris_organization_user_id
        left join calibrated_scores as cs
            on ut.worker_id = cs.worker_id and b.review_cycle_title = cs.review_cycle_title
)

select * from final
