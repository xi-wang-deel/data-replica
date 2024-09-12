-- dim_organization_syncari.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'syncari',
    tags = ['daily']
) }}

-- DO NOT CHANGE THE FIELD NAMES! ONLY ADD NEW COLUMNS AS NEEDED
-- REACH TO REVOPS + SYNCARI IF REMOVING A FIELD IS NEEDED
select
    -- IDs
    organization_id,
    account_id,

    -- STRINGs
    name,
    type,
    account_type,
    billing_country_code,
    industry,
    legal_company_name_clean,
    legal_entity_city,
    legal_entity_province,
    legal_entity_country_code,

    -- NUMBERs
    eor_contracts_count,
    noneor_contracts_count,
    org_age_in_months,

    -- BOOLEANs
    is_churn,

    -- DATEs
    crediting_window_start,
    crediting_window_end,
    crediting_window_end_original,
    first_payment_date,
    last_payment_date,
    first_payment_date_including_deposits,
    last_payment_date_including_deposits,
    first_prepaid_invoice_payment_date,
    last_prepaid_invoice_payment_date,

    -- TIMESTAMPs
    pts_target_first_payment_date,
    onboarding_check_list_completed_at,

    dbt_valid_from as updated_at
from {{ ref('export_deel_snowflake__dim_organization_snapshot') }}
where dbt_valid_to is null
