-- stg_deel_cards__users.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_cards',
    tags = ['hourly']
  )
}}

with final as (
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
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        dateofbirth as date_of_birth,
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        accepted_tac_at as tnc_accepted_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_cards', 'users') }}
    where
        serviceid = 4  -- prod
        and _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
