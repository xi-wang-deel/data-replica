-- stg_deel_public__eor_final_invoice_reports.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- ID's
        id as eor_final_invoice_report_id,
        payroll_event_id,
        eor_contract_id,

        -- Strings
        support_doc,
        description,
        submitted_by,
        type,
        state,
        item_reason,

        -- Numerics
        amount,

        -- Timestamps
        created_at,
        deleted_at,
        updated_at

    from {{ source('deel_public', 'eor_final_invoice_reports') }}
    where _fivetran_deleted = false
)

select *
from final
