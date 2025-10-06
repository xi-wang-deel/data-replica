-- stg_deel_public__cost_centers.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as cost_centers_id,
        client_legal_entity_id,

        -- Strings
        name,
        number,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured data

    from {{ source('deel_public_stream', 'cost_centers') }}
    where "_meta/op" != 'd'
)

select *
from final
