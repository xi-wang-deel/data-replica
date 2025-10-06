-- stg_deel_expense_cards__monthly_invoices

{{
  config(
    materialized = 'view',
    schema = 'deel_expense_cards',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        organization_id,
        id as monthly_invoice_id,
        legal_entity_id,

        -- Strings
        s3_key,
        invoice_month,
        status,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        created_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('cards_expense_cards', 'monthly_invoices') }}
    where _fivetran_deleted = false
)

select *
from final
