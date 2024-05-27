-- stg_deel_engage_billing.sql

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

        -- Timestamps
        status_changed_at,
        planned_stop_on_cycle as planned_stop_on_cycle_at,
        committed_until_cycle as committed_until_cycle_at,
        created_at,
        updated_at,
        _fivetran_synced

    from {{ source('deel_public', 'engage_billings') }}
    where
        _fivetran_deleted = false
)

select *
from final
