-- stg_deel_mobility__case_dates

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id,

        -- IDs
        case_id,
        organization_id,

        -- Strings
        type,
        details,
        name,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        deleted_at,
        _fivetran_synced,
        updated_at,
        created_at,
        due_date

        -- Semi-structured data

        -- Other

    from {{ source('deel_mobility', 'case_dates') }}
    where _fivetran_deleted = false
)

select *
from final
