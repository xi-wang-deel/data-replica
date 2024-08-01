-- fincrime_risk_scoring_organization_history.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['weekly'],
    post_hook = ['delete from {{this}} where saved_at < dateadd(month, -4, current_date)']
) }}

select
    organization_id,
    organization_normalized_risk_score,
    kyb_normalized_risk_score,
    account_verification_normalized_risk_score,
    client_payments_normalized_risk_score,
    sales_trust_normalized_risk_score,
    client_aggregation_normalized_risk_score,
    normalized_risk_score,
    current_timestamp(2) as saved_at
from {{ ref('fincrime_risk_scoring_organization') }}