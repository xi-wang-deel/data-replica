-- stg_deel_public__payment_methods.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as method_id,
        user_id as profile_id,
        organization_id,
        verify_attempts,
        payment_method,
        payload['status']::varchar as verification_status,
        is_active,
        is_default,
        is_cross_border,
        payload,
        refreshed_at,
        created_at,
        updated_at,
        null::timestamp_tz as deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'paymentmethods') }}
    where _fivetran_deleted = false
)

select *
from final
