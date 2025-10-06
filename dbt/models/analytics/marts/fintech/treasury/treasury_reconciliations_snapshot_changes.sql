-- treasury_reconciliations_snapshot_changes

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    unique_key = 'reconciliation_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        unique_key,
        reconciliation_id,

        -- Strings
        changed_fields,
        current_type_if_changed,
        previous_type_if_changed,
        current_deel_platform_id_if_changed,
        previous_deel_platform_id_if_changed,
        current_sender_id_if_changed,
        previous_sender_id_if_changed,
        current_receiver_id_if_changed,
        previous_receiver_id_if_changed,
        current_deel_platform_type_if_changed,
        previous_deel_platform_type_if_changed,

        -- Numerics
        snapshot_row_order,

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        dbt_valid_from,
        dbt_valid_to,
        change_recorded_at,

        -- Semi-structured data
        changed_fields_array

    from {{ ref('int_treasury_reconciliations_snapshot_changes') }}
)

select *
from final
