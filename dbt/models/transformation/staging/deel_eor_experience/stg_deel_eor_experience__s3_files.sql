-- stg_deel_eor_experience__s3_files

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as s3_file_id,


        -- Strings
        path,
        name,
        filetype as file_type,
        s3_key,

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        createdat as created_at,
        updatedat as updated_at

        -- Semi-structured data

    from {{ source('deel_eor_experience', 's3file') }}
    where
        _fivetran_deleted = false
)

select *
from final
