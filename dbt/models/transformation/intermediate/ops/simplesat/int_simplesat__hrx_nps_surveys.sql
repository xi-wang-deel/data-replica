--int_simplesat__hrx_nps_surveys.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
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

base_org as (
    select
        organization_id,
        is_churn
    from
        {{ ref('base_organization') }}
),

profiles as (
    select
        nps.customer_email,
        iff(tp.role is not null, 'client', 'worker') as survey_profile_type,
        max(iff(tp.role is not null, tp.organization_id, coalesce(aca.organization_id, p.last_organization_id))) as organization_id,
        max(iff(tp.role is not null, tp.profile_id, coalesce(p.profile_id, ca.worker_profile_id))) as profile_id,
        max(aca.contract_id) as contract_id,
        max(aca.business_unit) as business_unit,
        max(aca.primary_product_code) as primary_product_code
    from
        nps_surveys as nps
        left join custom_attributes as ca
            on nps.session = ca.session_id
        left join {{ ref('int_team_profiles') }} as tp
            on nps.customer_email = lower(tp.email)
        left join {{ ref('int_profile') }} as p
            on nps.customer_email = lower(p.email)
        left join {{ ref('int_contract_activity_daily') }} as aca
            on
                coalesce(p.profile_id, ca.worker_profile_id) = aca.worker_profile_id
                and nps.created::date = aca.date
                and aca.is_active_on_date = true
    group by 1, 2
),

final as (
    select

        -- IDs
        nps.id,
        nps.question_id,
        nps.ticket_id,
        nps.survey_id,
        nps.session,
        nps.customer_id,
        p.profile_id,
        p.organization_id,
        p.contract_id,

        -- Strings
        p.business_unit,
        p.primary_product_code,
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
        ca.survey_cohort,
        case
            when lower(survey_name) like '%onboarding%' then '1 - onboarding'
            when nps.survey_name = 'Quarterly NPS' and ca.survey_cohort = '3' then '2 - 3 months'
            when nps.survey_name = 'Quarterly NPS' and ca.survey_cohort = '6' then '3 - 6 months'
            when nps.survey_name = 'Quarterly NPS' and ca.survey_cohort = '9' then '4 - 9 months'
            when nps.survey_name = 'Quarterly NPS' and ca.survey_cohort = '12' then '5 - 12 months'
            when nps.survey_name = 'Quarterly NPS' and ca.survey_cohort between '15' and '21' then '6 - 1-2 years'
            when nps.survey_name = 'Quarterly NPS' and ca.survey_cohort between '24' and '33' then '7 - 2-3 years'
            when nps.survey_name = 'Quarterly NPS' and ca.survey_cohort >= '36' then '8 - 3+ years'
        end as cohort_category,
        p.survey_profile_type,

        -- Numerics
        nps.rating,

        -- Booleans
        nps.is_primary,
        iff(
            previous_customer_sentiment in ('negative', 'neutral') and nps.sentiment = 'positive'
            or previous_customer_sentiment = 'positive' and nps.sentiment in ('negative', 'neutral'), true, null
        ) as is_converted_customer,
        og.is_churn,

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
        left join custom_attributes as ca
            on nps.session = ca.session_id
        left join profiles as p
            on nps.customer_email = p.customer_email
        left join base_org as og
            on p.organization_id = og.organization_id
    where
        nps.question_metric = 'nps'
        and nps.survey_name ilike '%NPS%'
        and not (og.is_churn = true and date_trunc('month', nps.created) = '2024-11-01' and p.survey_profile_type = 'client')-- clause to remove sendout error to churned clients
        and not (p.organization_id = '151533' and date_trunc('month', nps.created) = '2024-12-01')--removing reseller Alignerr from December survey
)

select *
from final
