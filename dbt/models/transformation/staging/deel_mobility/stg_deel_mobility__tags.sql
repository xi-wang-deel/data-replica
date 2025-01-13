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
        created_at,
        updated_at

        --semi-structured

    from {{ source('deel_mobility', 'tags') }}
    where _fivetran_deleted = false
)

select *
from final
