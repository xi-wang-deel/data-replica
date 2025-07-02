-- int_csat_typeform_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily'],
    enabled = false
  )
}}

with csat_typeform as ( -- CSAT is measured on the day the survey is submitted, so we dont need a date spine here
    select *
    from {{ ref('int_csat_typeform') }}
),

csat_typeform_submissions as ( -- import CSAT Typeform data and aggregate by survey id and date of submission
    select
        submitted_at::date as date,
        submitted_at::date as submitted_date,
        survey_id,
        organization_id,
        unique_record_id,
        sf_manager_id,
        endpoint,
        sum(iff(is_csm_question, answer_value, null)) as csat_rate_csm,
        sum(iff(is_obm_question, answer_value, null)) as csat_rate_obm,
        sum(iff(is_onboarding_question, answer_value, null)) as csat_rate_onboarding,
        sum(iff(is_platform_question, answer_value, null)) as csat_rate_platform,
        sum(iff(is_pim_question, answer_value, null)) as csat_rate_pim
    from csat_typeform
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['date', 'survey_id', 'unique_record_id']) }} as unique_key,
        date,
        survey_id,
        endpoint,
        organization_id,
        sf_manager_id,
        csat_rate_csm,
        csat_rate_obm,
        csat_rate_pim,
        csat_rate_onboarding,
        csat_rate_platform,
        submitted_date
    from csat_typeform_submissions
)

select *
from final
