-- stg_deel_public__withdraw_method.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as withdraw_method_id,
        payment_method,
        user_id as profile_id,
        integration_id,
        payload,
        is_default,
        status,

        created_at,
        deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'withdraw_method') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
