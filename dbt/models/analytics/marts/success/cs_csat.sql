-- cs_csat

{{
  config(
    materialized = 'view',
    unique_key = 'unique_record_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'customer_success',
    tags = ['daily'],
  )
}}

with int_csat as (
    select *
    from {{ ref('int_csat') }}
),

final as (
    select
        -- IDs
        unique_record_id,
        survey_id,
        organization_id,
        question_id,
        participant_id,
        success_plan_gs_id,
        person_id,
        gs_company_id,
        success_plan_owner_id,
        pim_id,
        endpoint,
        -- Strings
        survey_type,
        question_title,
        question_category,
        survey_title,
        survey_name,
        name,
        email,
        pim_email,
        pim_name,
        obm_email,
        obm_name,
        survey_platform,
        -- Numerics
        csat_score,
        csat_percent,
        -- Timestamps
        submitted_at
    from int_csat
)

select *
from final