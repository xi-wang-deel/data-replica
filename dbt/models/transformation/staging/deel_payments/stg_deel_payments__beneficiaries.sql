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
        created_at,
        updated_at
        -- Semi-structured data

    from {{ source('deel_payments', 'beneficiaries') }}
    where _fivetran_deleted = false
)

select * from final
