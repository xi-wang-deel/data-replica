-- stg_deel_public__client_methods.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as client_method_id,
        user_id as profile_id,
        payment_method,
        payload['name']::varchar as bank_details_name,
        payload['email']::varchar as bank_details_email,
        payload['currency']::varchar as bank_details_currency,
        payload['legalType']::varchar as bank_details_legal_type,
        payload['accoutNumber']::varchar as bank_details_account_number,
        is_default,
        created_at,
        updated_at,
        deleted_at,
        _fivetran_deleted,
        _fivetran_synced,
        payload
    from {{ source('deel_public', 'client_methods') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
