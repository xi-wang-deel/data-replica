-- stg_deel_employment__third_parties.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as third_party_id,
        -- removed from source
        null::number as external_method_id,

        -- Strings
        name as third_party_name,
        label as third_party_label,
        country as third_party_country,
        type as third_party_type,

        -- Numerics


        -- Booleans
        is_archived,
        is_mandatory_for_all_entities,

        -- Dates

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

        -- Semi-structured data

    from {{ source('deel_employment_stream', 'third_parties') }}
    where
        "_meta/op" != 'd'
)

select *
from final
