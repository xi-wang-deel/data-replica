-- stg_deel_payments__beneficiaries.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as beneficiary_id,
        client_ref,
        profile_id,
        hris_profile_id,
        -- Strings
        name as beneficiary_name,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at
        -- Semi-structured data

    from {{ source('deel_payments_stream', 'beneficiaries') }}
    where "_meta/op" != 'd'
)

select * from final
