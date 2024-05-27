-- misclassification_signals.sql
{{
  config(
    materialized = 'table',
    unique_key = 'shield_agreement_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_shield',
    tags = ['daily']
  )
}}


select

    -- IDs
    misclassification_signal_id,
    contract_id,

    -- Strings
    signal_data_point,
    signal_status,

    -- Timestamps
    created_at,
    updated_at

from {{ ref('stg_deel_public__misclassification_signals') }}
