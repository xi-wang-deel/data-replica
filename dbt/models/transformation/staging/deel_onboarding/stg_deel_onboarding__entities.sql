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
        null::timestamp_tz as first_payroll_run_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at,
        flow_published_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_onboarding_stream', 'entities') }}
    where
        "_meta/op" != 'd'
        and
        deleted_at is null
)

select *
from final
