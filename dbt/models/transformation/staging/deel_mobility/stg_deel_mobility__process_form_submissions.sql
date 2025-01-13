-- stg_deel_mobility__process_form_submissions

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    unique_key = '',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as process_form_submission_id,
        form_requirement_id,
        form_submission_id,
        form_id,
        process_id,

        -- Strings
        status,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_mobility', 'process_form_submissions') }}
    where
        _fivetran_deleted = false
)

select *
from final
