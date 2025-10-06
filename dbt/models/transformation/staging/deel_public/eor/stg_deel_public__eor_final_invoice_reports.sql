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
        try_to_number(amount::varchar) as amount,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        deleted_at::timestamp_tz as deleted_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_public_stream', 'eor_final_invoice_reports') }}
    where "_meta/op" != 'd'
)

select *
from final
