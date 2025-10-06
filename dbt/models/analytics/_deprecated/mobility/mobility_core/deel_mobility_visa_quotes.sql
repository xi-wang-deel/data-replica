-- deel_mobility_visa_quotes.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'id',
    enabled = false,
    tags = ['hourly']
  )
}}

with final as (
    select
        vq.id,
        vq.assessment_id,
        vq.visa_type_id,
        p.profile_id as applicant_profile_id,
        vq.invoice_id,
        vt.name as visa_type,
        vt.country_code as visa_type_country,
        vq.quote_status,
        vq.quote_rejection_reason,
        vq.estimated_weeks_to_completion,
        vq.acceptance_date,
        vq.applicant_cost_currency,
        vq.dependent_cost_currency,
        vq.applicant_cost_amount,
        vq.dependent_cost_amount,
        vq.dependents_quantity,
        vq.invoice_processed_at,
        ap.residence_country as applicant_residence_country,
        ap.nationality as applicant_nationality,
        vq.created_at,
        vq.updated_at
    from
        {{ ref("stg_deel_mobility__visa_quotes") }} as vq
        left join
            {{ ref("stg_deel_mobility__visa_types") }} as vt
                on vt.id = vq.visa_type_id
        left join
            {{ ref("stg_deel_mobility__visa_applicants") }} as ap
                on ap.id = vq.applicant_id
        left join
            {{ ref("stg_deel_mobility__profiles") }} as p
                on p.id = ap.profile_id
)

select *
from final
