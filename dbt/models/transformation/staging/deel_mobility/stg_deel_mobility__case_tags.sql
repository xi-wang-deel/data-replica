-- stg_deel_mobility__case_tags.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}


with final as (
    select
        --ids
        id as case_tag_id,
        tag_id,
        case_id,

        --strings

        --numerics

        --dates

        --timestamps
        created_at,
        updated_at

        --semi-structured

    from {{ source('deel_mobility', 'case_tags') }}
    where _fivetran_deleted = false
)

select *
from final
