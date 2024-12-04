-- stg_deel_hr_suite__survey_settings

{{
  config(
    materialized = 'view',
    schema = 'deel_hr_suite',
    unique_key = 'survey_setting_id',
    tags = ['daily', 'deel_hr_suite', 'engage']
  )
}}

with final as (
    select
        -- IDs
        id as survey_setting_id,
        survey_id,

        -- Strings
        {{ convert_pascal_to_snake_case('type_slug') }} as survey_setting_type_slug,
        value as survey_setting_value,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

    from {{ source('deel_hr_suite', 'survey_settings') }}
    where
        _fivetran_deleted = false
)

select *
from final
