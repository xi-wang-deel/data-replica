-- stg_deel_public__worker_document_files

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        --IDs
        id as worker_document_file_id,
        worker_document_requirement_id,
        file_id,
        profile_id,
        hris_profile_id,

        -- Strings

        -- Numerics

        -- Booeleans

        -- Dates

        -- Timestamps
        created_at,
        archived_at

    from {{ source('deel_public', 'worker_document_files') }}
    where _fivetran_deleted = false
)

select *
from final
