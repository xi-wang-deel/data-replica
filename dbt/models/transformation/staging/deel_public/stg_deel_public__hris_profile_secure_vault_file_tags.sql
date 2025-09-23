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
        created_at::timestamp_tz as created_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_public_stream', 'hris_profile_secure_vault_file_tags') }}
    where "_meta/op" != 'd'
)

select *
from final
