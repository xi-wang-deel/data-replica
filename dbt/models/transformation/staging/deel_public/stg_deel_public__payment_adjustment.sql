-- stg_deel_public__payment_adjustment

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as payment_adjustment_id,
        -- IDs
        settlementinvoiceid as settlement_invoice_id,
        organizationid as organization_id,

        teamid as team_id,
        originatinginvoiceid as originating_invoice_id,

        -- Strings
        deelaccount as deel_account,
        currency,
        adjustmentreason as adjustment_reason,

        -- Numerics
        amount,

        -- Booleans
        settled,

        -- Dates

        -- Timestamps
        createdat as created_at,
        updatedat as updated_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'paymentadjustment') }}
    where
        _fivetran_deleted = false
        and deletedat is null
)

select *
from final
