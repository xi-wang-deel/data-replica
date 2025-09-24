-- stg_deel_public__hr_suite_organization_configurations

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'organization_configuration_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as organization_configuration_id,
        organization_id,
        last_updated_by_hris_organization_user_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        performance_enabled_at::timestamp_tz as performance_enabled_at,
        learning_enabled_at::timestamp_tz as learning_enabled_at,
        career_enabled_at::timestamp_tz as career_enabled_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        question_bank_enabled_at::timestamp_tz as question_bank_enabled_at,
        surveys_enabled_at::timestamp_tz as surveys_enabled_at,
        learning_ai_enabled_at::timestamp_tz as learning_ai_enabled_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_public_stream', 'hr_suite_organization_configurations') }}
    where
        "_meta/op" != 'd'
)

select *
from final
