-- stg_deel_eor_experience__template_instances.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        id as template_instance_id,
        template_id,
        google_drive_file_id,
        exported_s3_key,
        secondary_language_locale_id,

        -- Strings
        name,
        country_code,
        region_code,

        -- Timestamps
        created_at,
        updated_at

    from
        {{ source('deel_eor_experience', 'template_instances') }}
    where _fivetran_deleted = false

)

select *
from final
