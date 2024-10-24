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
        recorded_at,
        calculation_requested_at,
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_public', 'hr_suite_active_user_snapshots') }}
    where
        _fivetran_deleted = false
)

select *
from final
