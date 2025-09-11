--stg_deel_peo__peo_files.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        id as peo_file_id,
        public_id,
        deel_profile_id,

        -- Strings
        persisted_path_pattern,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured data
        parse_json(filenames::varchar) as filenames

    from {{ source('deel_peo_stream', 'peo_files') }}
    where "_meta/op" != 'd'
)

select *
from final
