-- stg_deel_payroll_management_metadata.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_management',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as metadata_id,
        entity_id,
        organization_id,

        -- Strings
        entity_type,
        key,
        searchable_value,


        -- Numerics
        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured data
        parse_json(value::varchar) as value

    from {{ source('deel_payroll_management_stream', 'metadata') }}
    where
        "_meta/op" != 'd'
)

select *
from final
