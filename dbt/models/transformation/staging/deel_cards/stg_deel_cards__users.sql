-- stg_deel_cards__users.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_cards',
    tags = ['hourly']
  )
}}

with source as (
    select
        * exclude (integrations),
        parse_json(integrations) as integrations
    from {{ source('deel_cards_stream', 'users') }}
    where
        serviceid = 4  -- prod
        and "_meta/op" != 'd'
),

final as (
    select
        -- IDs
        id as card_user_id,
        reference as contractor_id,
        serviceid as service_id,
        billingaddressid as billing_address_id,
        deliveryaddressid as delivery_address_id,
        integrations['NIUM']['customerHashId']::varchar as customer_hash_id,

        -- Strings
        firstname as first_name,
        lastname as last_name,
        nationality,
        email,
        mobile,
        countrycode as country_code,
        integrations['NIUM']['complianceStatus']::varchar as compliance_status,

        -- Numerics

        -- Booleans
        active as is_active,
        verified as is_verified,
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        dateofbirth::timestamp_tz as date_of_birth,
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,
        null::timestamp_tz as deleted_at,
        accepted_tac_at::timestamp_tz as tnc_accepted_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from source
)

select *
from final
