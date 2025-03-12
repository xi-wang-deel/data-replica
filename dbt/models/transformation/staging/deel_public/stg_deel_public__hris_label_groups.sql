-- stg_deel_public__hris_label_groups

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as hris_label_group_id,

        -- IDs
        organization_id,

        -- Strings
        name,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced,
        updated_at,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'hris_label_groups') }}
    where _fivetran_deleted = false
)

select *
from final
