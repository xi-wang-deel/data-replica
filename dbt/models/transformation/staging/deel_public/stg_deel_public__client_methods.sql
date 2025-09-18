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
        -- IDs
        id as client_method_id,
        user_id as profile_id,
        payments_method_uuid,
        organization_id,

        -- Strings
        payment_method,
        payload['name']::varchar as bank_details_name,
        payload['email']::varchar as bank_details_email,
        payload['currency']::varchar as bank_details_currency,
        payload['legalType']::varchar as bank_details_legal_type,
        payload['accoutNumber']::varchar as bank_details_account_number,

        -- Numerics

        -- Booleans
        is_default,
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at,
        flow_published_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        parse_json(payload) as payload
    from {{ source('deel_public_stream', 'client_methods') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
