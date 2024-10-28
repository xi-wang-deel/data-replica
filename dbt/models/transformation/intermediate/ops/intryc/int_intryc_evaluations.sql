-- int_intryc_evaluations.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['daily']
) }}

with
intryc_evaluations as ( -- CTE to get intryc evaluations
    select *
    from {{ ref('stg_intryc_deel__evaluations') }}
),

zd_users as (--CTE to get users details
    select *
    from {{ ref('int_zendesk_support_deel__users') }}
),

final as (
    select
    --Primary Key
        ev.evaluation_id,

        -- IDs
        ev.intryc_ticket_id,
        ev.zendesk_ticket_id,
        zdu.user_id::string as reviewee_zendesk_user_id,

        -- Strings
        ev.evaluation_status,
        ev.scorecard_name,
        ev.workload_name,
        ev.reason,
        ev.evaluation_comment,
        ev.evaluator_name,
        ev.evaluator_email,
        ev.reviewee_name,
        ev.reviewee_email,
        ev.sampling_rule_name,
        zdu.support_team_lead,
        zdu.pod_affiliation,
        zdu.user_age as agent_age,
        zdu.agent_cohort,
        zdu.agent_cohort_starting_flag,

        -- Numerics
        ev.scorecard_pass_rate,
        ev.score,
        ev.evaluation_duration_in_seconds,

        -- Booleans
        ev.is_passed,

        -- Dates

        -- Timestamps
        ev.created_at,
        ev.updated_at,
        ev.completed_at

    -- Semi-structured data

    from
        intryc_evaluations as ev
        left join zd_users as zdu
            on ev.reviewee_email = zdu.email
)

select *
from final
