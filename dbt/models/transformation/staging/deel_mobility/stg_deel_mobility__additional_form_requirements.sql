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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_mobility_stream', 'additional_form_requirements') }}
    where "_meta/op" != 'd'
)

select *
from final
