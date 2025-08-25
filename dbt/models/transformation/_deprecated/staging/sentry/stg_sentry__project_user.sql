-- stg_sentry__project_user

{{
  config(
    materialized = 'view',
    schema = 'sentry',
    tags = ['daily'],
    enabled = false
  )
}}

with final as (
    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['identifier', '_fivetran_id', 'project_id']) }} as pk,

        -- IDs
        identifier as project_user_id,
        _fivetran_id, --Unique identifier for the record as managed by Fivetran
        project_id,

        -- Strings
        ip_address as project_user_ip_address,
        tag_value as project_user_tag_value,
        avatar_url as project_user_avatar_url,
        email as project_user_email,
        name as project_user_name,
        hash as project_user_hash,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('sentry', 'project_user_deprecated_20250326_000000') }} -- Using a temporary deprecated table to work around a Fivetran issue until we get it sorted.
    where _fivetran_deleted = false
)

select *
from final
