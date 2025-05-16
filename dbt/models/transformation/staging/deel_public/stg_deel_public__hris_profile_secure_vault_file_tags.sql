-- stg_deel_public__hris_profile_secure_vault_file_tags

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['hris_secure_vault_file_id', 'document_tag_id']) }} as unique_key,

        -- IDs
        hris_secure_vault_file_id,
        document_tag_id,
        organization_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'hris_profile_secure_vault_file_tags') }}
    where _fivetran_deleted = false
)

select *
from final
