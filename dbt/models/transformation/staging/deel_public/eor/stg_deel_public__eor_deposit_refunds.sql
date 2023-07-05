-- stg_deel_public__eor_deposit_refunds.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as deposit_refund_id,
        eor_contract_id,
        refund_statement_id as refund_invoice_id,
        client_method_id,
        amount,
        total,
        refunded_off_platform as is_refunded_off_platform,
        confirmed_at,
        created_at,
        updated_at,
        deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'eor_deposit_refunds') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
