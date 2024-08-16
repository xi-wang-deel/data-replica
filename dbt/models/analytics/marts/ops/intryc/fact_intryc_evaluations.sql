-- fact_intryc_evaluations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'intryc',
    tags = ['daily']
) }}

with zd_users as (--CTE to get users details
    select *
    from
        {{ ref('int_zendesk_support_deel__users') }}
),

org_chart_relationships as (--CTE to get users TLs details
    select *
    from
        {{ ref('int_deel_engage_deel_org_chart') }}
),

final as (
    select
    --Primary Key
        ev.evaluation_id,

        -- IDs
        ev.intryc_ticket_id,
        ev.zendesk_ticket_id,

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
        org.department as reviewee_department,
        org.manager_deel_work_email as reviewee_direct_manager_email,
        org.manager_name as reviewee_direct_manager_name,
        zdu.pod_affiliation,
        zdu.user_age as agent_age,
        zdu.agent_cohort,

        -- Numerics
        ev.scorecard_pass_rate,
        ev.score,

        -- Booleans
        ev.is_passed,

        -- Dates

        -- Timestamps
        ev.created_at,
        ev.updated_at,
        ev.completed_at

    -- Semi-structured data

    from
        {{ ref('stg_intryc_deel__evaluations') }} as ev
        left join zd_users as zdu
            on ev.reviewee_email = zdu.email
        left join org_chart_relationships as org
            on ev.reviewee_email = org.deel_work_email
)

select *
from final
