-- stg_deel_mobility__petition_ai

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
        id as petition_ai_id,

        -- IDs
        case_id,

        -- Strings
        status,
        name,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        created_at,
        last_generated_at,
        deleted_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_mobility', 'petition_ai') }}
    where _fivetran_deleted = false
)

select *
from final
