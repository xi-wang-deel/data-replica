-- stg_deel_public__verification_letter_organization_settings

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

        -- IDs
        id as verification_letter_organization_settings_id,
        setup_by_profile_id,
        organization_id,

        -- Strings
        email,
        name,
        job_title,

        -- Numerics

        -- Booleans
        _fivetran_deleted,
        enabled,

        -- Dates

        -- Timestamps
        created_at,
        _fivetran_synced,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'verification_letter_organization_settings') }}
    where _fivetran_deleted = false
)

select * from final
