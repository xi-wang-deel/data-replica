-- int_treasury_reconciliations_snapshot_changes

{{ config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
) }}

with snapshot_changes as (
    select
        *,
        row_number() over (partition by reconciliation_id order by dbt_valid_from asc) as snapshot_row_order,
        lag(type) over (partition by reconciliation_id order by dbt_valid_from asc) as previous_type,
        lag(deel_platform_id) over (partition by reconciliation_id order by dbt_valid_from asc) as previous_deel_platform_id,
        lag(sender_id) over (partition by reconciliation_id order by dbt_valid_from asc) as previous_sender_id,
        lag(receiver_id) over (partition by reconciliation_id order by dbt_valid_from asc) as previous_receiver_id,
        lag(deel_platform_type) over (partition by reconciliation_id order by dbt_valid_from asc) as previous_deel_platform_type
    from {{ ref('int_treasury_reconciliations_snapshot') }}
),

identify_changes as (
    select
        reconciliation_id,
        snapshot_row_order,
        dbt_valid_from,
        dbt_valid_to,
        dbt_updated_at,
        type,
        deel_platform_id,
        sender_id,
        receiver_id,
        deel_platform_type,
        updated_at,
        -- previous values
        previous_type,
        previous_deel_platform_id,
        previous_sender_id,
        previous_receiver_id,
        previous_deel_platform_type,
        -- identify changes
        (type is distinct from previous_type) as has_type_changed,
        (deel_platform_id is distinct from previous_deel_platform_id) as has_deel_platform_id_changed,
        (sender_id is distinct from previous_sender_id) as has_sender_id_changed,
        (receiver_id is distinct from previous_receiver_id) as has_receiver_id_changed,
        (deel_platform_type is distinct from previous_deel_platform_type) as has_deel_platform_type_changed,
        has_type_changed
        or has_deel_platform_id_changed
        or has_sender_id_changed
        or has_receiver_id_changed
        or has_deel_platform_type_changed as has_any_field_changed
    from snapshot_changes
    where snapshot_row_order > 1
),

-- we build an array with the fields that have changed, and show the values of current and previous in two columns (null if there are no changes)
map_changes as (
    select
        {{ dbt_utils.generate_surrogate_key(['reconciliation_id', 'snapshot_row_order']) }} as unique_key,
        reconciliation_id,
        snapshot_row_order,
        dbt_valid_from,
        dbt_valid_to,
        dbt_updated_at as change_recorded_at,
        updated_at,
        -- building an array that will store the values that have changed
        array_compact(array_construct(
            iff(has_type_changed, 'type', null),
            iff(has_deel_platform_id_changed, 'deel_platform_id', null),
            iff(has_sender_id_changed, 'sender_id', null),
            iff(has_receiver_id_changed, 'receiver_id', null),
            iff(has_deel_platform_type_changed, 'deel_platform_type', null)
        )) as changed_fields_array,
        array_to_string(changed_fields_array, ', ') as changed_fields,
        -- showing values if they have changed, null otherwise
        iff(has_type_changed, type, null) as current_type_if_changed,
        iff(has_type_changed, previous_type, null) as previous_type_if_changed,
        iff(has_deel_platform_id_changed, deel_platform_id, null) as current_deel_platform_id_if_changed,
        iff(has_deel_platform_id_changed, previous_deel_platform_id, null) as previous_deel_platform_id_if_changed,
        iff(has_sender_id_changed, sender_id, null) as current_sender_id_if_changed,
        iff(has_sender_id_changed, previous_sender_id, null) as previous_sender_id_if_changed,
        iff(has_receiver_id_changed, receiver_id, null) as current_receiver_id_if_changed,
        iff(has_receiver_id_changed, previous_receiver_id, null) as previous_receiver_id_if_changed,
        iff(has_deel_platform_type_changed, deel_platform_type, null) as current_deel_platform_type_if_changed,
        iff(has_deel_platform_type_changed, previous_deel_platform_type, null) as previous_deel_platform_type_if_changed
    from identify_changes
    where has_any_field_changed
    group by all
),

final as (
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

    from map_changes
)

select *
from final
