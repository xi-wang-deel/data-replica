-- int_csat_typeform_daily.sql

{{
  config(
    materialized = 'view',
    schema = 'success',
    tags = ['daily']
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
        sf_manager_id,
        endpoint,
        sum(iff(question_id in ('f3VMW8jTgp2X'), answer_value, null)) as csat_rate_csm,
        sum(iff(question_id in ('vqwz8NfBUhnE', 'umvmvDM2yA1s', 'JiPLxZCWthEX'), answer_value, null)) as csat_rate_obm,
        sum(iff(question_id in ('b9wlppkhVAlu', 'vDnS3EvgbaUf', 'l5hmOfHStY5f'), answer_value, null)) as csat_rate_onboarding,
        sum(iff(question_id in ('BdoL19Dq0oYr', 'xlDVEHO0xvbE', 'RscCZ0hcrSlT'), answer_value, null)) as csat_rate_platform
    from csat_typeform
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['date', 'survey_id']) }} as unique_key,
        date,
        survey_id,
        endpoint,
        organization_id,
        sf_manager_id,
        csat_rate_csm,
        csat_rate_obm,
        csat_rate_onboarding,
        csat_rate_platform,
        submitted_date
    from csat_typeform_submissions
)

select *
from final
