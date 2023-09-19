{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}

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