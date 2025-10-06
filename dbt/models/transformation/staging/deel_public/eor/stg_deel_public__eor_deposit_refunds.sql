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
        try_to_number(amount::varchar) as amount,
        try_to_number(total::varchar) as total,
        refunded_off_platform as is_refunded_off_platform,
        confirmed_at::timestamp_tz as confirmed_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_public_stream', 'eor_deposit_refunds') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
