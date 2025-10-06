-- stg_deel_public__organization_payment_terms.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as organization_payment_terms_id,
        organization_id,

        -- Strings
        description as netx_description,
        type as netx_type,
        status as netx_status,

        -- Numerics
        days_until_payment_due as netx_days_until_payment_due,
        fee as netx_fee,

        -- Booleans

        -- Dates
        -- Timestamps
        created_at as created_at,
        updated_at as updated_at

        -- Semi-structured data
    from {{ source('deel_public', 'organization_payment_terms') }}
    where _fivetran_deleted = false
)

select *
from final
