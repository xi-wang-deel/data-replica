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
        created_at,
        updated_at

    from {{ source('deel_mobility', 'petition_ai_reviews') }}
    where _fivetran_deleted = false
)

select *
from final
