-- stg_deel_mobility__form_requirements.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    unique_key = 'form_requirement_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as form_requirement_id,
        country_requirement_process_id,
        form_id,
        process_status_id,

        -- Strings
        user_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        deleted_at,
        archived_at,
        _fivetran_synced,

        -- Semi-structured data
        visa_types,
        case_type_ids

    from {{ source('deel_mobility', 'form_requirements') }}
    where _fivetran_deleted = false
)

select *
from final
