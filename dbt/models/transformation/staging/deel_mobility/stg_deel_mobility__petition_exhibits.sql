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
        created_at,
        updated_at

        --semi-structured

    from {{ source('deel_mobility', 'petition_exhibits') }}
    where _fivetran_deleted = false
)

select *
from final
