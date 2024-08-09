{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['salesforce'],
    enabled = false
  )
}}

select
    opportunity_id,

    days_in_prequalification,
    days_in_salesqualified,
    days_in_evaluation,
    days_in_proposalnegotiation,
    days_in_mutualagreement,
    days_in_onboarding,

    first_prequalification_date,
    first_salesqualified_date,
    first_evaluation_date,
    first_proposalnegotiation_date,
    first_mutualagreement_date,
    first_onboarding_date

from
    {{ ref('sf_stage_processing_time') }}
