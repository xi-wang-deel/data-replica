-- stg_deel_employment__third_party_g2n_mapping_groups

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as third_party_g2n_mapping_group_id,
        g2n_mapping_group_id,
        third_party_id,
        icp_id,
        country_g2n_mapping_group_id,
        legal_entity_id,

        -- Strings
        state,
        icp_name,
        g2n_mapping_group_name,
        mapping_scope,
        -- Numerics


        -- Booleans


        -- Dates

        -- Timestamps
        reviewed_at,
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_employment', 'third_party_g2n_mapping_groups') }}
    where
        _fivetran_deleted = false
)

select *
from final
