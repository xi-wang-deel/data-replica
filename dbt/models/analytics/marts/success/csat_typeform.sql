-- csat_typeform

{{
  config(
    materialized = 'table',
    unique_key = 'unique_record_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'customer_success',
    tags = ['daily'],
  )
}}

with int_cs_csat_typeform as (
    select *
    from {{ ref('int_csat_typeform') }}
),

final as (
    select
        -- IDs
        unique_record_id,
        organization_id,
        entity_id,
        profile_id,
        survey_id,
        question_id,
        answer_id,
        endpoint,
        org_country_key,

        -- Strings
        country_name,
        profile_email,
        obm_email,
        csm_email,
        manager_email,
        manager_type,
        survey_type,
        question_title,
        question_category,
        answer_type,
        answer_type_category,
        answer_value,
        answer_value_text,

        -- Numerics
        answer_value_numeric,
        question_order as question_order_numeric,

        -- Booleans
        is_csm_question,
        is_obm_question,
        is_pim_question,
        is_onboarding_question,
        is_platform_question,
        is_last_submission,
        is_last_platform_rating,

        -- Dates

        -- Timestamps
        submitted_at,
        updated_at

        -- JSON
    from int_cs_csat_typeform

)

select *
from final
