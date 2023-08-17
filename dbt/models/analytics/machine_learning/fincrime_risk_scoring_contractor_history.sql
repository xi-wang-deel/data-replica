-- fincrime_risk_scoring_contractor_history.sql

{{ config(
    materialized = 'incremental',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['weekly'],
    full_refresh = false,
    post_hook = ['delete from {{this}} where saved_at < dateadd(month, -4, current_date)']
) }}

select
    profile_id,
    is_blocked,
    account_verification_normalized_risk_score,
    basic_identity_normalized_risk_score,
    identity_normalized_risk_score,
    contracts_normalized_risk_score,
    client_payments_normalized_risk_score,
    deel_card_normalized_risk_score,
    deel_advance_normalized_risk_score,
    withdrawals_normalized_risk_score,
    normalized_risk_score,
    current_timestamp(2) as saved_at
from {{ ref('fincrime_risk_scoring_contractor') }}