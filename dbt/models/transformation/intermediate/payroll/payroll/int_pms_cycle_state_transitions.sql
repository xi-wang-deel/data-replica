-- int_pms_cycle_state_transitions.sql

{{
  config(
    materialized = 'table',
    unique_key = 'uuid',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

-- jinja variable for ordered list of states
{% set state_order_mapping = [
    (1, 'NEW'),
    (2, 'GATHERING_INPUTS'),
    (3, 'INPUTS_SUBMITTED'),
    (4, 'PROCESSING'),
    (5, 'PENDING_REVIEW'),
    (6, 'PENDING_APPROVAL'),
    (7, 'PENDING_OUTPUTS'),
    (8, 'COMPLETED'),
    (9, 'DEACTIVATED'),
    (10, 'CANCELED')
] %}

with data_source as (
    select *
    from {{ ref('stg_landing__deel_payroll_management__cycles') }}
),

-- state order mapping (numeric order for each state)
state_order as (
    {% for row in state_order_mapping %}
        select
            {{ row[0] }} as state_order,
            '{{ row[1] }}' as state_name
        {% if not loop.last %}union all{% endif %}
    {% endfor %}
),

-- identify the previous state for each row
-- adds a flag if this is the first state for the given cycle_id
base as (
    select
        uuid,
        cycle_id,
        updated_at,
        state,
        estuary_meta_operation = 'c' as is_first_state_change,
        lag(state) over (partition by cycle_id order by updated_at) as prev_state
    from data_source
),

-- keep only rows where the state changed (or first state in the cycle)
state_changes as (
    select
        uuid,
        cycle_id,
        state,
        prev_state,
        is_first_state_change,
        updated_at as state_created_at
    from base
    where state != prev_state or prev_state is null
),

-- add end time for each state and mark the last state in the cycle
with_next as (
    select
        *,
        lag(state_created_at) over (partition by cycle_id order by state_created_at) as prev_state_created_at,
        row_number() over (partition by cycle_id order by state_created_at desc) = 1 as is_last_state_change
    from state_changes
),

-- classify state change type as ADVANCEMENT or REVERSION
-- based on comparing numeric state_order values
classified_states as (
    select
        w.*,
        so.state_order as state_order,
        po.state_order as prev_state_order,
        -- calculate state duration in minutes
        round(datediff(second, w.prev_state_created_at, w.state_created_at) / 60.0, 2) as elapsed_minutes,
        case
            when po.state_order < so.state_order then 'ADVANCEMENT'
            when po.state_order > so.state_order then 'REVERSION'
        end as change_type
    from with_next as w
        left join state_order as so on w.state = so.state_name
        left join state_order as po on w.prev_state = po.state_name
),

final as (
    select
        -- IDs
        uuid,
        cycle_id,

        -- Strings
        prev_state,
        state,
        change_type,

        -- Numerics
        prev_state_order,
        state_order,
        elapsed_minutes,

        -- Booleans
        is_first_state_change,
        is_last_state_change,

        -- Dates

        -- Timestamps
        prev_state_created_at,
        state_created_at

    from classified_states
)

select *
from final
