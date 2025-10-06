-- stg_deel_mobility__tags.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}


with final as (
    select
        --ids
        id as tag_id,

        --strings
        name,

        --numerics

        --dates

        --timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        --semi-structured

    from {{ source('deel_mobility_stream', 'tags') }}
    where "_meta/op" != 'd'
)

select *
from final
