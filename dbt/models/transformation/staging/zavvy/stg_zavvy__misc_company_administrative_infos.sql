-- stg_zavvy__misc_company_administrative_infos.sql

{{
  config(
    materialized = 'view',
    schema = 'zavvy',
    unique_key = 'misc_company_administrative_infos_id',
    tags = ['daily', 'zavvy']
  )
}}


with final as (
    select
        -- IDs
        id as misc_company_administrative_infos_id,
        company_id,

        -- Strings

        -- Numerics

        -- Booleans
        is_paying,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('zavvy_public', 'misc_company_administrative_infos') }}
    where
        _fivetran_deleted = false
)

select *
from final
