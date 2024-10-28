-- stg_deel_admin__payments_transaction_info

{{
  config(
    materialized = 'view',
    schema = 'deel_admin',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        payments_transaction_id,
        organization_id,
        withdrawal_id,

        -- Strings
        payment_type,
        review_status,
        allocation_status,
        org_id_source,

        -- Numerics
        allocated_amount
        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data
    from
        {{ source('deel_admin', 'payments_transaction_info') }}
    where
        _fivetran_deleted = false
)

select *
from final
