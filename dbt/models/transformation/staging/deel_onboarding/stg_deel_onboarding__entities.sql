-- stg_deel_onboarding__entities.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_onboarding',
    unique_key = 'entity_id',
    tags = ['hourly', 'onboarding']
  )
}}

with final as (
    select
        -- IDs
        id as entity_id,
        external_id,
        external_public_id,

        -- Strings
        type,
        country_code,
        external_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        first_payroll_run_at,
        created_at,
        updated_at,
        deleted_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_onboarding', 'entities') }}
    where
        _fivetran_deleted = false
        and
        deleted_at is null
)

select *
from final
