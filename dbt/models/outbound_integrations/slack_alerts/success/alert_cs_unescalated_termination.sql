-- alert_cs_unescalated_termination.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with contracts as (
    select
        'eor' as contract_type,
        organization_id,
        termination_created_at,
        termination_request_step__reason as termination_reason,
        eor_contract_id,
        eor_employee_contract_admin_dash_link
    from {{ ref('dim_eor_contracts') }}
    where
        is_termination_in_progress = 1
        and termination_is_addressable = true
        and (
        -- If today is Monday (1), include Friday (3d), Saturday (2d), and Thursday (4d)
            dayofweek(current_date) = 1 and termination_created_at::date in (
                current_date - interval '2 day',
                current_date - interval '3 day',
                current_date - interval '4 day'
            )
            -- Otherwise (Tue–Fri), just include 2 days ago
            or (
                dayofweek(current_date) between 2 and 5
                and termination_created_at::date = current_date - interval '2 day'
            )
        )

    union all

    select
        'shield' as contract_type,
        organization_id,
        termination_created_at,
        termination_reason,
        contract_id,
        admin_dash_link
    from {{ ref('dim_contracts') }}
    where
        is_shielded = true
        and is_termination_addressable = true
        and (
        -- If today is Monday (1), include Friday (3d), Saturday (2d), and Thursday (4d)
            dayofweek(current_date) = 1 and termination_created_at::date in (
                current_date - interval '2 day',
                current_date - interval '3 day',
                current_date - interval '4 day'
            )
            -- Otherwise (Tue–Fri), just include 2 days ago
            or (
                dayofweek(current_date) between 2 and 5
                and termination_created_at::date = current_date - interval '2 day'
            )
        )
),

terminations as (
    select
        contracts.*,
        do.csm,
        do.name as organization_name,
        array_construct(csm.slack_user_id, csm_mgr.slack_user_id) as slack_user_id
    from contracts
        left join {{ ref('dim_organization') }} as do
            on contracts.organization_id = do.organization_id
        left join {{ ref('dim_deel_org_chart_relationships') }} as csm
            on do.csm_email = csm.deel_work_email
        left join {{ ref('dim_deel_org_chart_relationships') }} as csm_mgr
            on csm.manager_deel_work_email = csm_mgr.deel_work_email
    where do.csm_email is not null and csm.slack_user_id is not null and csm_mgr.slack_user_id is not null
),

gainsight_activity as (
    select
        organization_id,
        iff(
            is_escalation = true or has_the_issue_been_escalated = true
            or lower(type_name) = 'client escalation', true, false
        ) as has_issue_been_escalated,
        case
            when
                lower(type_name) in ('addressable contract cancellation', 'non-addressable contraction')
                or subject ilike any (
                    '%risk%', '%csm churn%', '%termination 1 eor%', '%terminating 1 eor%',
                    '%churn%', '%contraction%', '%termination%', '%own entity%', '%resignation%'
                )
                then subject
            else 'false'
        end as relevant_gs_note
    from {{ ref('gainsight_activity_timeline') }}
    where created_date > dateadd('month', -3, current_date())
),

orgs_with_unescalated_termination as (
    select
        organization_id,
        array_unique_agg(relevant_gs_note) as notes_array,
        array_unique_agg(has_issue_been_escalated) as escalation_array
    from gainsight_activity
    group by 1
    having (count(case when relevant_gs_note <> 'false' then 1 end) = 0 and max(has_issue_been_escalated) = false)
)

select terminations.*
from terminations
    inner join orgs_with_unescalated_termination as unescalated
        on terminations.organization_id = unescalated.organization_id
