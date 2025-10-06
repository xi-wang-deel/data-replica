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
        try_to_numeric(bonus::varchar, 38, 2) as bonus_amount,
        try_to_numeric(amount::varchar, 38, 2) as amount,
        try_to_numeric(total::varchar, 38, 2) as total,
        try_to_numeric(revenue::varchar, 38, 2) as revenue,
        try_to_numeric(deel_commission::varchar, 38, 2) as deel_commission,

        -- Booleans
        confirmed as is_confirmed,
        was_amount_edited,
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates
        -- Timestamps
        "when"::timestamp_ntz as reported_at,
        reviewed_at::timestamp_tz as reviewed_at,
        created_at::timestamp_ntz as created_at,
        deleted_at::timestamp_ntz as deleted_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        null::variant as accounting_integrations_data
    from {{ source('deel_public_stream', 'hourly_report') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
        and {{ filter_out_test_contract_id('contract_id') }}
)

select *
from final
