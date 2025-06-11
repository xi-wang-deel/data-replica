-- stg_deel_public__engage_billing

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}



with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['id', 'dbt_valid_to']) }} as unique_key,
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
        dbt_valid_from,
        dbt_valid_to

    from {{ ref('deel_public__engage_billing_snapshot') }}
    where
        _fivetran_deleted = false
)

select *
from final