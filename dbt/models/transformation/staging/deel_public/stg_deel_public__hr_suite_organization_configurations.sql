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
        performance_enabled_at,
        learning_enabled_at,
        career_enabled_at,
        created_at,
        updated_at,
        question_bank_enabled_at,
        surveys_enabled_at,
        learning_ai_enabled_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_public', 'hr_suite_organization_configurations') }}
    where
        _fivetran_deleted = false
)

select *
from final
