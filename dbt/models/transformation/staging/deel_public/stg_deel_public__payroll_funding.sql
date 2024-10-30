-- stg_deel_public__payroll_funding.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id::string as payroll_funding_id,
        legal_entity_id::string as legal_entity_id,
        payroll_event_external_id,
        invoice_id::string as funding_invoice_id,

        -- Strings
        status as funding_status,

        -- Numerics
        amount as funding_amount,

        -- Booleans

        -- Dates

        -- Timestamps
        payment_completion_date as funding_payment_completed_at,
        created_at as funding_created_at,
        updated_at as funding_updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'payroll_funding') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
