--stg_deel_mobility__petition_ai_reviews.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}

with final as (
    select
        --ids
        id as petition_ai_review_id,
        s3_file_id,
        petition_id,

        --strings
        status,

        --boolean

        --timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_mobility_stream', 'petition_ai_reviews') }}
    where "_meta/op" != 'd'
)

select *
from final
