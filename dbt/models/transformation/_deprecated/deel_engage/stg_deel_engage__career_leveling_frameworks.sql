-- stg_deel_engage__career_levelling_framework

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'career_leveling_framework_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        id as career_leveling_framework_id,

        -- Strings
        name as career_leveling_framework_name,
        color_in_hex,

        -- Numerics
        company_id,
        position,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

    from {{ source('zavvy_public', 'career_leveling_frameworks') }}
    where
        _fivetran_deleted = false
)

select *
from final
