-- payment_issues.sql

{{
  config(
    materialized = 'view',
    unique_key = 'payment_issues_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

select
    -- IDs
    payment_issue_id,
    payment_id,
    profile_id,
    recall_transaction_id,
    provisional_credit_in_transaction_id,
    provisional_credit_out_transaction_id,

    -- Strings
    assignee_email,
    status,
    recall_status,
    payment_status,
    payment_country,
    payment_currency,
    payment_provider,
    recall_currency,
    provisional_credit_in_currency,
    provisional_credit_out_currency,

    -- Numerics
    payment_amount,
    payment_amount_usd,
    recall_amount,
    recall_amount_usd,
    provisional_credit_in_amount,
    provisional_credit_in_amount_usd,
    provisional_credit_out_amount,
    provisional_credit_out_amount_usd,
    balance_usd_after_provisional_credit_out,

    -- Booleans
    is_eligible_for_provisional_credit,

    -- Dates

    -- Timestamps
    created_at,
    payment_created_at,
    recall_created_at,
    provisional_credit_in_created_at,
    provisional_credit_out_created_at,
    next_client_payment_due_at

    -- Semi-structured data
from {{ ref('int_payment_issues') }}
