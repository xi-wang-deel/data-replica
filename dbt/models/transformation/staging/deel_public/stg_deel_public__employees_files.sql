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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced

    from {{ source('deel_public_stream', 'employees_files') }}
    where "_meta/op" != 'd' 
    and deleted_at is null
)

select *
from final
