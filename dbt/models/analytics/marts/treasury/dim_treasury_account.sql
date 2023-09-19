-- dim_treasury_account.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}

with

treasury__accounts_agg as (
    select
        tfa.financial_account_id,
        tfa.opening_date,
        tfa.closing_date,
        count(ftt.financial_transaction_id) as total_transactions,
        count(iff(ftt.created_at < tfa.opening_date, ftt.financial_transaction_id, null)) as total_transactions_before_opening_date,
        count(iff(ftt.created_at > tfa.closing_date, ftt.financial_transaction_id, null)) as total_transactions_after_closing_date
    from
        {{ ref('stg_deel_treasury__accounts') }} as tfa
        left join {{ ref('fact_treasury_transactions') }} as ftt
            on tfa.financial_account_id = ftt.financial_account_id
    group by 1,2,3
    order by 1
)

select
    -- IDs
    tfa.financial_account_id,
    tfa.financial_institution_id,
    tfa.treasury_legal_entity_id,
    tfa.iban,
    tfa.swift,
    tfa.account_number,
    tfa.routing_number,
    -- Strings
    tc.code as currency_code,
    tc.name as currency_name,
    tc.type as currency_type,
    tfa.account_use,
    tfa.account_type,
    tfa.account_status,
    tfa.name,
    -- Numerics
    taa.total_transactions,
    taa.total_transactions_before_opening_date,
    taa.total_transactions_after_closing_date,
    -- Booleans
    tfa.is_active,
    -- Dates
    tfa.opening_date,
    tfa.closing_date,
    -- Timestamps
    tfa.created_at
    -- Semi-structured data

from {{ ref('stg_deel_treasury__accounts') }} tfa
    left join {{ ref('stg_deel_treasury__currencies') }} tc
        on tc.currency_id = tfa.currency_id
    left join treasury__accounts_agg as taa
        on tfa.financial_account_id = taa.financial_account_id
order by tfa.financial_account_id