-- stg_deel_billing__fee_billing_invoices.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_billing',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as sequence_id,
        invoice_public_id as invoice_oid,
        fee_billing_setting_id,

        -- Strings
        billing_type,
        cycle_identifier,

        -- Numerics
        -- Booleans

        -- Dates
        invoice_issue_date::date as invoice_issue_date,

        -- Timestamps
        created_at,
        updated_at,
        billed_at,

        -- Semi-structured data
        exchange_rates

    from
        {{ source('deel_billing', 'fee_billing_invoices') }}
    where
        _fivetran_deleted = false
        and deleted_at is null

)

select *
from final
