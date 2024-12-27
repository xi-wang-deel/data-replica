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
        created_at,
        updated_at,
        deleted_at

    from {{ source('deel_public', 'hris_profile_secure_vault_folders') }}
    where _fivetran_deleted = false
)

select *
from final
