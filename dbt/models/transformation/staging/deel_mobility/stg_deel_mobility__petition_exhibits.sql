-- stg_deel_mobility__petition_exhibits.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}


with final as (
    select
        --ids
        id as petition_exhibit_id,
        petition_id,
        petition_exhibit_criteria_summary_id,
        exhibit_sub_criteria_id,

        --strings
        summary,

        --numerics
        position,

        --dates

        --timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        --semi-structured

    from {{ source('deel_mobility_stream', 'petition_exhibits') }}
    where "_meta/op" != 'd'
)

select *
from final
