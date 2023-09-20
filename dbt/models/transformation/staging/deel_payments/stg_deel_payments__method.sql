-- stg_deel_payments__method.sql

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
        id as payment_method_id,

        -- Strings
        status,
        provider,
        client_ref,
        provider_ref,
        method_name,
        client_type,

        -- Numerics
        funds_distribution,

        -- Booleans
        "DEFAULT"::boolean as is_default,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        archived_at,
        deleted_at,

        -- Semi-structured data
        data
    from {{ source('deel_payments', 'method') }}
    where _fivetran_deleted = false
)

select * from final