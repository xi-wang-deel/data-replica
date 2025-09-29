-- int_eor_termination_logs.sql

{{
  config(
    materialized = 'table',
    unique_key = 'transition_log_id',
    schema = 'contracts',
    enabled = false,
    tags = ['hourly']
  )
}}

with final as (
    select distinct
        --primary key
        ttl.transition_log_id,

        --ids
        ttl.previous_status_id,
        ttl.next_status_id,
        ttl.termination_flow_id,
        ttl.profile_id,

        --strings
        ttl.termination_transition_step,
        tsp.name as previous_status_name,
        tsp.friendly_name as previous_status_friendly_name,
        tsn.name as next_status_name,
        tsn.friendly_name as next_status_friendly_name,
        u.email as actioner_email,

        --timestamps
        ttl.created_at as next_status_timestamp,
        iff(ttl_prev.created_at is not null, ttl_prev.created_at, tf.created_at) as previous_status_timestamp,

        -- other
        datediff(minutes, previous_status_timestamp, next_status_timestamp) as duration_in_minutes,
        round(datediff(minutes, previous_status_timestamp, next_status_timestamp) / 60, 2) as duration_in_hours

    from
        {{ ref('stg_deel_eor_experience__termination_transition_logs') }} as ttl
        left join {{ ref('stg_deel_eor_experience__termination_flows') }} as tf
            on ttl.termination_flow_id = tf.termination_id
        left join {{ ref('stg_deel_eor_experience__termination_statuses') }} as tsp
            on ttl.previous_status_id = tsp.status_id
        left join {{ ref('stg_deel_eor_experience__termination_statuses') }} as tsn
            on ttl.next_status_id = tsn.status_id
        left join {{ ref('stg_deel_eor_experience__termination_transition_logs') }} as ttl_prev
            on
                ttl.previous_status_id = ttl_prev.next_status_id
                and ttl.termination_flow_id = ttl_prev.termination_flow_id
                and ttl.created_at > ttl_prev.created_at
        left join {{ ref('stg_deel_public__users') }} as u
            on ttl.profile_id = u.user_id
)

select *
from final
