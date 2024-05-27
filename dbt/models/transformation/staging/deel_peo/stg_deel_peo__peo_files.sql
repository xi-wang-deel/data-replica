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
        created_at,
        updated_at,

        -- Semi-structured data
        filenames

    from {{ source('deel_peo', 'peo_files') }}
    where _fivetran_deleted = false
)

select *
from final
