--int_zendesk_support_deel__calls_metrics

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

with zd_users as (
    select *
    from {{ ref('stg_zendesk_support_deel__users') }}
),

final as (
    select

    -- IDs
        c.call_metric_id,
        c.ticket_id,
        c.agent_id,

        -- Strings
        c.direction,
        c.completion_status,
        c.call_recording_consent,
        u.name as agent_name,
        u.support_team_lead as agent_support_team_lead,
        u.pod_affiliation as agent_pod_affiliation,
        lag(c.completion_status) over (partition by c.ticket_id order by c.created_at asc) as previous_call_completion_status,

        -- Numerics
        c.duration,
        c.wait_time,
        c.hold_time,
        c.talk_time,
        c.time_to_answer,
        c.wrap_up_time,
        c.consultation_time,
        c.phone_number,
        u.user_age as agent_age,
        rank() over (partition by c.ticket_id order by c.created_at asc) as call_rank,

        -- Booleans

        -- Dates

        -- Timestamps
        c.created_at,
        c.updated_at,

        -- Semi-structured data

        case
            when call_rank = 1 then 'New'
            when call_rank != 1 and previous_call_completion_status in ('failed', 'abandoned_on_hold') then 'No-Answer Follow-up'
            when call_rank != 1 and previous_call_completion_status = 'completed' then 'Update Follow-up'
            else 'Other - Undefined'
        end as call_category_type

    from
        {{ ref('stg_zendesk_support_deel__calls_metrics') }} as c
        left join zd_users as u
            on c.agent_id = u.user_id
    where c.agent_id is not null
)

select *
from final
