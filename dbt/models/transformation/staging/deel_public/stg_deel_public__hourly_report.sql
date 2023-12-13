-- stg_deel_public__hourly_report.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
) }}

with final as (
    select
        -- Primary Key
        id::string as hourly_report_id,

        -- Foreign Keys
        contract_id::string as contract_id,
        invoice_id,
        shield_source_invoice_id,
        shield_source_contract_id,
        reporter_id as reporter_profile_id,
        reviewer_profile_id,
        remover_profile_id,
        deposit_id,
        payment_cycle_id,
        recurring_report_id,
        invoice_report_category_id,
        service_report_id,

        -- Strings
        description,
        status,
        deposit_accrual_type,
        currency,
        filename,
        title,
        review_reason,
        type,
        delete_reason,

        -- Numerics
        bonus as bonus_amount,
        amount,
        total,
        revenue,
        deel_commission,

        -- Booleans
        confirmed as is_confirmed,
        was_amount_edited,

        -- Dates
        -- Timestamps
        "WHEN" as reported_at,
        reviewed_at,
        created_at,
        deleted_at,
        _fivetran_deleted,
        _fivetran_synced,

        -- Semi-structured data
        accounting_integrations_data
    from {{ source('deel_public', 'hourly_report') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
