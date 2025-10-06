-- stg_deel_public__hris_profile_secure_vault_files.sql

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
        id as hris_profile_secure_vault_file_id,
        file_id,
        hris_profile_id,
        hris_profile_secure_documents_folder_id,
        created_by_id,
        deleted_by_id,
        organization_id,

        -- Strings
        metadata,
        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        last_downloaded_at::timestamp_tz as last_downloaded_at,
        deleted_at::timestamp_tz as deleted_at,
        created_at::timestamp_tz as created_at

    from {{ source('deel_public_stream', 'hris_profile_secure_vault_files') }}
    where "_meta/op" != 'd'
)

select *
from final
