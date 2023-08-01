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
        -- Primary Key
        id::int as organization_payment_terms_id,

        -- Foreign Keys
        organization_id::int as organization_id,

        -- Strings
        description::text as netx_description,
        type::text as netx_type,
        status::text as netx_status,

        -- Numerics
        days_until_payment_due::int as netx_days_until_payment_due,

        -- Booleans

        -- Dates
        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at,
        dbt_updated_at::timestamp_tz as dbt_updated_at,
        dbt_valid_from::timestamp_tz as dbt_valid_from,
        dbt_valid_to::timestamp_tz as dbt_valid_to,
        _fivetran_synced::timestamp_tz as _fivetran_synced,
        _fivetran_deleted::boolean as _fivetran_deleted

        -- Semi-structured data
    from
        {{ ref('deel_public__organization_payment_terms_snapshot') }}
)

select *
from final
