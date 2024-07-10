{{ config(
    materialized = "table",
    schema = "simplesat",
    tags = ['simplesat']
) }}

with nps_surveys as (
    select *
    from
        {{ ref('stg_simplesat__surveys') }}
),

custom_attributes as (
    select *
    from
        {{ ref('stg_simplesat__custom_attributes') }}
),

customer_support_tickets_to_date as (
    select
        nps.customer_email,
        case
            when (count(t.ticket_id) = 0) then '1 - No Support Interaction'
            when (count(t.ticket_id) = 1) then '2 - Minimal Support Seekers'
            when (count(t.ticket_id) in ('2', '3')) then '3 - Occasional Support Users'
            when (count(t.ticket_id) in ('4', '5')) then '4 - Frequent Support Engagers'
            when (count(t.ticket_id) >= 6) then '5 - High Support Interactors'
        end as user_category_based_on_support_tickets_count_to_date
    from
        nps_surveys as nps
        left join {{ ref('stg_zendesk_support_deel__users') }} as u
            on nps.customer_email = u.email
        left join {{ ref('stg_zendesk_support_deel__tickets') }} as t
            on
                u.user_id = t.requester_id
                and nps.created >= t.created_at
    group by 1
)

select

    -- IDs
    nps.id,
    nps.question_id,
    nps.ticket_id,
    nps.survey_id,
    nps.session,
    nps.customer_id,

    -- Strings
    nps.question_title,
    nps.question_metric,
    nps.question_type,
    nps.sentiment,
    lag(nps.session) over (partition by nps.customer_id order by nps.created) as previous_customer_session,
    lag(nps.sentiment) over (partition by nps.customer_id order by nps.created) as previous_customer_sentiment,
    nps.channel,
    iff(nps.survey_name in ('HRX NPS 2023', 'HRX NPS Feb 2023'), 'HRX Onboarding NPS Survey', nps.survey_name) as survey_name,
    nps.answer_label,
    nps.reason,
    nps.customer_name,
    nps.customer_email,
    nps.customer_company_name,
    nps.comment,
    nps.follow_up_answer_comment,
    nps.follow_up_answer_question_title,
    nps.follow_up_answer_question_type,
    t.user_category_based_on_support_tickets_count_to_date,
    try_to_number(regexp_substr(ca.survey_cohort, '[0-9]+')) as survey_cohort_month,
    case
        when lower(survey_name) like '%onboarding%' then '1 - onboarding'
        when survey_name = 'Quarterly NPS' and survey_cohort_month = '3' then '2 - 3 months'
        when survey_name = 'Quarterly NPS' and survey_cohort_month = '6' then '3 - 6 months'
        when survey_name = 'Quarterly NPS' and survey_cohort_month = '9' then '4 - 9 months'
        when survey_name = 'Quarterly NPS' and survey_cohort_month = '12' then '5 - 12 months'
        when survey_name = 'Quarterly NPS' and survey_cohort_month between '15' and '21' then '6 - 1-2 years'
        when survey_name = 'Quarterly NPS' and survey_cohort_month between '24' and '33' then '7 - 2-3 years'
        when survey_name = 'Quarterly NPS' and survey_cohort_month >= '36' then '8 - 3+ years'
    end as cohort_category,

    -- Numerics
    nps.rating,

    -- Booleans
    nps.is_primary,
    iff(
        previous_customer_sentiment in ('negative', 'neutral') and nps.sentiment = 'positive'
        or previous_customer_sentiment = 'positive' and nps.sentiment in ('negative', 'neutral'), true, null
    ) as is_converted_customer,

    -- Dates

    -- Timestamps
    nps.created,
    nps.question_modified,
    nps.survey_modified,
    nps.modified

    -- Variants

    -- Custom

from
    nps_surveys as nps
    left join customer_support_tickets_to_date as t
        on nps.customer_email = t.customer_email
    left join custom_attributes as ca
        on nps.session = ca.session_id
where
    nps.question_metric = 'nps'
    and nps.survey_name ilike '%NPS%'
