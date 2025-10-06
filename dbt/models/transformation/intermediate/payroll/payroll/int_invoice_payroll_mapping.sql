-- int_invoice_payroll_mapping

{{
  config(
    materialized = 'table',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        ipr.invoice_payroll_mapping_id,
        ipr.payroll_event_id,
        ipr.invoice_id,
        cs.contract_oid as invoice_contract_oid,

        -- Strings
        cs.contract_type_main,
        i.status as invoice_status,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        ipr.created_at,
        ipr.updated_at

        -- Semi-structured data

        -- Other

    from {{ ref('stg_deel_public__invoice_payroll_mappings') }} as ipr
        inner join {{ ref('stg_deel_public__invoice') }} as i
            on ipr.invoice_id = i.invoice_id
        inner join {{ ref('stg_deel_public__contract') }} as cs
            on i.contract_id = cs.contract_id
)

select *
from final
