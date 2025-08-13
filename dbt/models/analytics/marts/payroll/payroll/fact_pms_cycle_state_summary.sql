-- fact_pms_cycle_state_summary.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'cycle_id',
    tags = ['hourly']
) }}

{% set states = [
  'INPUTS_SUBMITTED',
  'PROCESSING',
  'PENDING_REVIEW',
  'PENDING_APPROVAL',
  'PENDING_OUTPUTS'
] %}

{% set backward_transitions = [
    ('INPUTS_SUBMITTED', 'GATHERING_INPUTS'),
    ('PROCESSING', 'GATHERING_INPUTS'),
    ('PENDING_REVIEW', 'GATHERING_INPUTS'),
    ('PENDING_REVIEW', 'PROCESSING'),
    ('PENDING_APPROVAL', 'PROCESSING'),
    ('PENDING_OUTPUTS', 'PROCESSING'),
    ('COMPLETED', 'PROCESSING')
] %}

{% set forward_transitions = [
    ('INPUTS_SUBMITTED', 'PROCESSING'),
    ('PROCESSING', 'PENDING_REVIEW'),
    ('PENDING_REVIEW', 'PENDING_APPROVAL'),
    ('PENDING_APPROVAL', 'PENDING_OUTPUTS'),
    ('PENDING_OUTPUTS', 'COMPLETED')
] %}

with data_source as (
    select *
    from {{ ref('int_pms_cycle_state_transitions') }}
),

/*
    The CTEs below were created to calculate the duration, in minutes, of a cycle state;
    The total duration will be the difference between the first time that state occurred in the cycle and the last time it occurred;
    The sum of all these metrics will not give the total cycle duration!
*/

state_time_bounds as (
    select
        cycle_id,
        prev_state,
        min(prev_state_created_at) as state_start_time,
        max(state_created_at) as state_end_time
    from data_source
    where prev_state is not null
    group by all
),

state_durations as (
    select
        cycle_id,
        prev_state,
        round(
            datediff(second, state_start_time, state_end_time) / 60.0,
            2
        ) as state_duration_minutes
    from state_time_bounds
),

pivoted as (
    select
        cycle_id,
        {% for state in states %}
            max(case when prev_state = '{{ state }}' then state_duration_minutes end)
                as minutes_{{ state | lower }}{% if not loop.last %},{% endif %}
        {% endfor %}
    from state_durations
    group by all
),
/* END of cte to calculate state duration */


/* The CTE below counts specific transition reversals */
backward_counts as (
    select
        cycle_id,
        {% for from_state, to_state in backward_transitions %}
            sum(
                case
                    when
                        prev_state = '{{ from_state }}'
                        and state = '{{ to_state }}' then 1
                    else 0
                end
            ) as count_{{ from_state | lower }}_to_{{ to_state | lower }}{% if not loop.last %},{% endif %}
        {% endfor %}
    from data_source
    group by all
),

/* The CTE below counts specific transitions */
special_counts as (
    select
        cycle_id,
        sum(case when state = 'DEACTIVATED' then 1 else 0 end)
            as count_any_state_to_deactivated,
        sum(case when prev_state = 'DEACTIVATED' and state != 'CANCELED' then 1 else 0 end)
            as count_deactivated_to_previous_state,
        sum(case when state = 'CANCELED' then 1 else 0 end)
            as count_any_state_to_canceled,
        sum(case when prev_state = 'CANCELED' then 1 else 0 end)
            as count_canceled_to_previous_state
    from data_source
    where prev_state is not null --removing first event since it is not a transition
    group by cycle_id
),

/* The CTE below counts the number of transitions and the total duration per cycle */
cycle_totals as (
    select
        cycle_id,
        sum(elapsed_minutes) as total_transition_elapsed_minutes,
        count(*) as count_transitions
    from data_source
    where prev_state is not null --removing first event since it is not a transition
    group by all
),

/* The CTE below creates string columns showing all states in a cycle */
transition_state_order_path as (
    select
        cycle_id,
        listagg(prev_state_order::string, '') within group (order by prev_state_created_at asc) as state_path
    from data_source
    where prev_state is not null --removing first event since it is not a transition
    group by all
),

/*
    The CTE below calculates the duration of specific forward transitions throughout the cycle
    If the cycle has two or more transitions of the same type,
        the elapsed time for all transitions of that type will be added together.
*/
forward_transition_durations as (
    select
        cycle_id,
        {% for from_state, to_state in forward_transitions %}
            sum(
                case
                    when
                        prev_state = '{{ from_state }}'
                        and state = '{{ to_state }}' then elapsed_minutes
                    else 0
                end
            ) as minutes_{{ from_state | lower }}_to_{{ to_state | lower }}{% if not loop.last %},{% endif %}
        {% endfor %}
    from data_source
    where prev_state is not null
    group by all
),

final as (
    select
        -- IDs
        p.cycle_id,

        -- Strings
        op.state_path,

        -- Numerics
        -- Duration columns from `states` set
        {% for state in states %}
            p.minutes_{{ state | lower }},
        {% endfor %}

        -- Sum forward transition elapsed time
        {% for from_state, to_state in forward_transitions %}
            ftd.minutes_{{ from_state | lower }}_to_{{ to_state | lower }},
        {% endfor %}

        -- Count columns from backward_counts
        {% for from_state, to_state in backward_transitions %}
            bc.count_{{ from_state | lower }}_to_{{ to_state | lower }},
        {% endfor %}

        -- Special transition counts
        sc.count_any_state_to_deactivated,
        sc.count_any_state_to_canceled,
        sc.count_deactivated_to_previous_state,
        sc.count_canceled_to_previous_state,

        -- Total numbers per cycle
        ct.total_transition_elapsed_minutes,
        ct.count_transitions

        -- Booleans
        -- Dates
        -- Timestamps

    from pivoted as p
        left join backward_counts as bc
            on p.cycle_id = bc.cycle_id
        left join special_counts as sc
            on p.cycle_id = sc.cycle_id
        left join cycle_totals as ct
            on p.cycle_id = ct.cycle_id
        left join transition_state_order_path as op
            on p.cycle_id = op.cycle_id
        left join forward_transition_durations as ftd
            on p.cycle_id = ftd.cycle_id
)

select *
from final
