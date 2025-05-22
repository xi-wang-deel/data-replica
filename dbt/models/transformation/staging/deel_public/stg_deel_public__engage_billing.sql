-- stg_deel_public__engage_billing

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'engage_billing_id',
    tags = ['hourly']
  )
}}



with final as (
    select
        -- IDs
        id as engage_billing_id,
        organization_id,

        -- Strings
        status,

        -- Numerics
        committed_billable_seats,

        -- Booleans
        legacy_enabled,
        platform_enabled,
        has_used_trial,

        -- Timestamps
        status_changed_at,
        planned_stop_on_cycle as planned_stop_on_cycle_at,
        committed_until_cycle as committed_until_cycle_at,
        package_type,
        created_at,
        updated_at,
        trial_start_date,
        trial_end_date,
        _fivetran_synced

    from {{ source('deel_public', 'engage_billings') }}
    where
        _fivetran_deleted = false
)

select *
from final
