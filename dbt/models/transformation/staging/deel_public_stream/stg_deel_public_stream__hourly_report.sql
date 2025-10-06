-- stg_deel_public_stream__hourly_report

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as hourly_report_id,

        -- IDs
        deposit_id,
        adjustment_service_id,
        milestone_cycle_id,
        pro_rata_payment_id,
        shield_source_contract_id,
        service_report_id,
        line_item_tax_id,
        shield_source_invoice_id,
        recurring_report_id,
        invoice_id,
        adjustment_request_id,
        off_cycle_id,
        invoice_report_category_id,
        payment_cycle_id,
        work_statement_id,
        approval_request_id,
        public_id as hourly_report_uuid,
        hourly_report_preset_id,
        reviewer_profile_id,
        remover_profile_id,
        contract_id,
        reporter_id,

        -- Strings
        title,
        description,
        delete_reason,
        "_meta/op" as meta_op,
        deposit_accrual_type,
        review_reason,
        filename,
        client_category,
        service_period,
        currency,
        type,
        status,
        source_currency,

        -- Numerics
        source_total,
        revenue,
        deel_commission,
        bonus,
        total,
        tax,
        exchange_rate,
        source_bonus,
        amount,

        -- Booleans
        confirmed,
        is_sealed,
        was_amount_edited,

        -- Dates

        -- Timestamps

        -- Semi-structured data
        accounting_integrations_data_old,
        exchange_rate_info,


        -- Other
        flow_published_at,
        updated_at,
        created_at,
        reviewed_at,
        deleted_at

    from {{ source('deel_public_stream', 'hourly_report_live') }}
    where "_meta/op" != 'd'
)

select *
from final
