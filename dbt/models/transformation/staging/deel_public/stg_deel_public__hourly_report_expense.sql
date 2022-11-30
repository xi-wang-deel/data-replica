{{ config(
    materialized = "view",
    schema = "deel_public",
    tags = ["hourly", "transform"]
) }}

select
    -- Primary Key
    hourly_report_id::string as hourly_report_id,

    -- Foreign Keys
    contract_id::string as contract_id,
    invoice_id,
    shield_source_invoice_id,
    shield_source_contract_id,
    reporter_profile_id,
    reviewer_profile_id,
    remover_profile_id,
    deposit_id,
    payment_cycle_id,
    recurring_report_id,
    invoice_report_category_id,

    -- Strings
    description,
    status,
    currency,
    filename,
    title,
    review_reason,
    type,
    delete_reason,

    -- Numerics
    bonus_amount,
    amount,
    total,
    revenue,
    deel_commission,

    -- Booleans
    is_confirmed,

    -- Dates
    -- Timestamps
    reported_at,
    reviewed_at,
    created_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced,

    -- Semi-structured data
    accounting_integrations_data
from {{ ref('hourly_report_snapshot') }}
where lower(type) = 'expense' and dbt_valid_to is null