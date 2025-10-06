-- stg_deel_public__hris_profile_secure_vault_folders.sql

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
        id as hris_profile_secure_vault_folder_id,
        hris_profile_id,
        deleted_by_id,
        created_by_id,

        -- Strings
        name,
        description,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at

    from {{ source('deel_public_stream', 'hris_profile_secure_vault_folders') }}
    where "_meta/op" != 'd'
)

select *
from final
