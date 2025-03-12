-- stg_deel_public__hris_labels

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
        id as hris_label_id,

        -- IDs
        hris_label_group_id,

        -- Strings
        name,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced,
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'hris_labels') }}
    where _fivetran_deleted = false
)

select *
from final
