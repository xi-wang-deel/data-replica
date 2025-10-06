-- stg_deel_engage__misc_company_administrative_infos

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'misc_company_administrative_infos_id',
    tags = ['daily', 'engage'],
    enabled = false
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
