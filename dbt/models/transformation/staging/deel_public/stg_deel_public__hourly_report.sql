-- stg_deel_public__hourly_report.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id::string as hourly_report_id,
        public_id as hourly_report_uuid,
        contract_id::string as contract_id,
        invoice_id,
        reporter_id as reporter_profile_id,
        reviewer_profile_id,
        remover_profile_id,
        deposit_id,
        payment_cycle_id,
        recurring_report_id,
        invoice_report_category_id,
        service_report_id,
        adjustment_service_id,
        approval_request_id,
        shield_source_contract_id,
        shield_source_invoice_id,
        hourly_report_preset_id,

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
        to_date(service_period || '-01') as service_period,

        -- Numerics
        bonus as bonus_amount,
        amount,
        total,
        revenue,
        deel_commission,

        -- Booleans
        confirmed as is_confirmed,
        was_amount_edited,
        _fivetran_deleted,

        -- Dates
        -- Timestamps
        "WHEN" as reported_at,
        reviewed_at,
        created_at,
        deleted_at,
        _fivetran_synced,

        -- Semi-structured data
        accounting_integrations_data
    from {{ source('deel_public', 'hourly_report') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
        and {{ filter_out_test_contract_id('contract_id') }}
)

select *
from final
