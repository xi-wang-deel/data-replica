-- stg_deel_admin__payments_transaction_info.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_admin',
    tags = ['hourly']
  )
}}

with final as (
    select
        payments_transaction_id,
        payment_type,
        review_status
    from
        {{ source('deel_admin', 'payments_transaction_info') }}
    where
        _fivetran_deleted = false
)

select *
from final
