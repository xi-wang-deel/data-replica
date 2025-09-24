-- stg_deel_public__hr_suite_active_user_snapshots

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
        id as hr_suite_active_user_snapshot_id,
        organization_id,

        -- Strings

        -- Numerics
        total_active_worker_users_count,
        total_active_client_users_count,
        total_active_uniq_users_count,

        -- Booleans

        -- Dates

        -- Timestamps
        recorded_at::timestamp_tz as recorded_at,
        calculation_requested_at::timestamp_tz as calculation_requested_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_public_stream', 'hr_suite_active_user_snapshots') }}
    where
        "_meta/op" != 'd'
)

select *
from final
