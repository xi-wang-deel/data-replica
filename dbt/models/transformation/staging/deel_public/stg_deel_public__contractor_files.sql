-- stg_deel_public__contractor_files.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as file_id,
        profileid as profile_id,
        requirementid as requirement_id,

        -- Strings
        filename as file_name,
        filenames as file_names,
        status,
        rejectionreason as rejection_reason,
        update_notes,
        source,
        documenttype as document_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        createdat as created_at,
        approvedat as approved_at

        -- Semi-structured data

    from {{ source('deel_public', 'contractorfiles') }}
    where _fivetran_deleted = false
)

select *
from final
