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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at,
        archived_at::timestamp_tz as archived_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        parse_json(visa_types) as visa_types,
        parse_json(case_type_ids) as case_type_ids

    from {{ source('deel_mobility_stream', 'form_requirements') }}
    where "_meta/op" != 'd'
)

select *
from final
