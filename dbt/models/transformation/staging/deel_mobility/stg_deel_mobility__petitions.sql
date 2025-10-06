-- stg_deel_mobility__petitions.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}


with final as (
    select
        --ids
        id as petition_id,
        s3_file_id,
        process_id,
        exhibit_list_s3_file_id,

        --strings
        name,
        address,
        classification_description,

        --numerics

        -- booleans
        is_manually_uploaded,
        finished_ai_check,

        --dates

        --timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at

        --semi-structured

    from {{ source('deel_mobility_stream', 'petitions') }}
    where "_meta/op" != 'd'
)

select *
from final
