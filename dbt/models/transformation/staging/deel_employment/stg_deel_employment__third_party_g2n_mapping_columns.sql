-- stg_deel_employment__third_party_g2n_mapping_columns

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
        id as third_party_g2n_mapping_column_id,
        third_party_g2n_mapping_group_id,
        g2n_column_id,

        -- Strings
        category,
        sub_category,
        g2n_column_name,
        -- Numerics


        -- Booleans


        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_employment', 'third_party_g2n_mapping_columns') }}
    where
        _fivetran_deleted = false
)

select *
from final
