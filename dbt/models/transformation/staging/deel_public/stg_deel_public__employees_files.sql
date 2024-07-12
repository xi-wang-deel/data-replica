-- stg_deel_public__employees_files.sql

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
        id::string as file_id,
        requirement_id,
        employee_external_id,
        public_id,
        uploader_id,

        -- Strings
        filenames,
        source,


        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced as fivetran_synced

    from {{ source('deel_public', 'employees_files') }}
    where _fivetran_deleted = false and deleted_at is null
)

select *
from final
