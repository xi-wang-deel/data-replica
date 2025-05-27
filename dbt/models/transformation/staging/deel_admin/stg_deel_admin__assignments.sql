-- stg_deel_admin__assignments

{{
  config(
    materialized = 'view',
    schema = 'deel_admin',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        id as assignment_id,
        entity_id,
        assignee_id,

        -- Strings
        entity_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced,
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_admin', 'assignments') }}
    where _fivetran_deleted = false
)

select *
from final
