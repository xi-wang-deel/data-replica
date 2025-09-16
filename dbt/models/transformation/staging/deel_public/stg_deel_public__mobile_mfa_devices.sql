-- stg_deel_public__mobile_mfa_devices

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        user_id,
        device_id,
        id as mobile_mfa_device_id,

        -- Strings
        device_model,
        device_os,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        created_at,
        opted_out_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'mobile_mfa_devices') }}
    where _fivetran_deleted = false
)

select *
from final
