-- withdrawals.sql

{{
  config(
    materialized = 'view',
    unique_key = 'withdrawal_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

select
    -- IDs
    withdrawal_id,
    automation_rule_id,
    transaction_id,
    external_transaction_id,
    withdrawer_profile_id,
    account_number,
    withdrawal_method,
    client_method,
    payments_method_uuid,
    last_payin_organization_id,

    -- Strings
    status,
    reference,
    payment_method,
    type,
    city,
    state,
    post_code,
    country,
    currency,
    conversion_rate,
    settlement_currency,
    beneficiary_name,
    ict_card_brand,
    transaction_currency,
    transaction_currency_with_crypto,
    used_psp,
    purpose,
    approval_required_reason,
    custom_payment_method,
    payment_provider,

    -- Numerics
    settlement_amount,
    revenue,
    transaction_amount,
    withdrawal_amount_usd,

    -- Booleans
    skip_fees,
    is_net_new_per_withdrawer_profile_id_payment_provider,
    is_net_new_per_withdrawer_profile_id_payment_provider_currency,
    is_delayed,

    -- Dates

    -- Timestamps
    paid_at,
    created_at,
    updated_at,
    first_ever_failed_cancelled_at,
    first_ever_paid_at,
    first_eta_at,
    last_eta_at,
    first_succeeded_at,
    last_succeeded_at

    -- Semi-structured data
from {{ ref('fact_withdrawals') }}
