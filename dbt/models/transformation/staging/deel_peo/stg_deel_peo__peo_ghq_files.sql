--stg_deel_peo__peo_ghq_files.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        id as peo_ghq_file_id,
        public_id,
        general_employer_questionnaire_id,
        peo_file_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_peo_stream', 'peo_ghq_files') }}
    where "_meta/op" != 'd'
)

select *
from final
