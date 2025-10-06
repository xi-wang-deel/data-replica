-- stg_deel_public__employee_bank_info.sql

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
        id as employee_bank_info_id,
        employeeid as employee_profile_id,

        -- Strings
        status,

        -- Numerics

        -- Booleans

        -- Timestamps
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,
        deletedat::timestamp_tz as deleted_at,

        -- Semi-structured data
        parse_json(payload) as payload

    from {{ source('deel_public_stream', 'employeebankinfo') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
