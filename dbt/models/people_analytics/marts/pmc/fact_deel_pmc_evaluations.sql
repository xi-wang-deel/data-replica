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
    'downward_overall_performance': [
        "How would you rate the team member''s overall performance?",
        'How would you rate the team members overall performance?'
    ],
    'downward_award': [
        'I would significantly award this person for their performance contributions compared to their peers.'
    ]
} %}

with review_cycle_info as (
    select
        rc.review_cycle_id,
        rc.title as review_cycle_title,
        rc.description as review_cycle_description,
        rc.starts_at as review_cycle_starts_at,
        rc.published_at as review_cycle_published_at,
        rc.created_by_hris_organization_user_id as review_cycle_created_by
    from {{ ref('stg_deel_hr_suite__review_cycles') }} as rc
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

answer_option_answers as (
    select
        aoa.answer_id,
        ao.label as selected_option_label,
        ao.value as selected_option_value,
        aoa.created_at as answer_created_at,
        aoa.calibration_for_id
    from {{ ref('stg_deel_hr_suite__answer_option_answers') }} as aoa
        inner join {{ ref('stg_deel_hr_suite__answer_options') }} as ao on aoa.answer_option_id = ao.answer_option_id
    qualify row_number() over (partition by aoa.answer_id order by aoa.created_at desc) = 1
),

user_answers_with_options as (
    select
        ass.scopeable_id as review_cycle_id,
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
)
,

submitted_feedbacks as (
    select
        f.review_cycle_id,
        f.feedback_id,
        f.reviewer_hris_organization_user_id as reviewer_id,
        f.reviewee_hris_organization_user_id as reviewee_id,
        f.type_slug as feedback_type,
        f.submitted_at as feedback_submitted_at,
        f.form_id
    from {{ ref('stg_deel_hr_suite__feedbacks') }} as f
    where
        f.submitted_at is not null
        and f.type_slug in ('auto_shared_feedback', 'self_shared_feedback')
)
,

reduced_submissions as (
    select
        s.*,
        o.*
    from {{ ref('stg_deel_hr_suite__form_submissions') }} as s
        inner join user_answers_with_options as o
            on s.form_submission_id = o.form_submission_id
),

answers as (
    select
        rci.review_cycle_id,
        rci.review_cycle_title,
        rci.review_cycle_description,
        rci.review_cycle_starts_at,
        sf.feedback_id,
        sf.reviewer_id,
        sf.reviewee_id,
        sf.feedback_type,
        sf.feedback_submitted_at,
        o.question_id,
        o.question_text,
        o.answer_id,
        o.rich_text_answer,
        o.answer_created_at,
        o.calibrated_at,
        o.calibrated_by_hris_organization_user_id,
        o.selected_option_label as answer_option_label,
        o.selected_option_value as answer_option_value,
        o.calibration_for_id,
        row_number() over (
            partition by sf.feedback_id, o.question_id
            order by o.answer_created_at desc
        ) as rn
    from submitted_feedbacks as sf
        inner join review_cycle_info as rci
            on sf.review_cycle_id = rci.review_cycle_id
        inner join reduced_submissions as o
            on
                sf.form_id = o.form_id
                and sf.reviewer_id = o.user_id
    where rci.review_cycle_id in ('bdcfdc45-edc0-46f4-83ea-6aea00d86607', 'ac663ccc-9065-4c73-a8a5-153bca924bed')
    qualify rn = 1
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
                ) then answer_option_value
            end), 2) as {{ label }}{% if not loop.last %}, {% endif %}
        {% endfor %}
    from answers
    group by all
),

final as (
    select
        b.review_cycle_id,
        b.review_cycle_title,
        ut.worker_id,
        b.reviewee_id,
        {% for label in questions_map.keys() %}
            max({{ label }}) as {{ label }}{% if not loop.last %}, {% endif %}
        {% endfor %}
    from base as b
        left join user_table as ut
            on b.reviewee_id = ut.hris_organization_user_id
    group by all
)

select * from final
