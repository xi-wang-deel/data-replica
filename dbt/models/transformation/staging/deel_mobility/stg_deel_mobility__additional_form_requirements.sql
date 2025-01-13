-- stg_deel_mobility__additional_form_requirements.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    unique_key = 'additional_form_requirement_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as additional_form_requirement_id,
        process_id,
        form_id,
        requested_by,

        -- Strings
        status,
        requested_from,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        deleted_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_mobility', 'additional_form_requirements') }}
    where _fivetran_deleted = false
)

select *
from final
