-- slack_deel__centralized_payroll_reporting.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['hourly']
  )
}}

{% set reporting_start_week = ("'2024-11-25'") %} -- reporting start date
{% set kpis_to_compare = [
    ['zd_total_tickets_resolved', 'tickets_total_solved', 'zd_solved_tickets'],
    ['zd_frt_pct', 'tickets_pct_first_reply_time_sla_tickets_adherence', 'zd_frt'],
    ['zd_nrt_pct', 'tickets_pct_next_reply_time_sla_instances_adherence', 'zd_nrt'],
    ['zd_tpt_solved_within_24hs_pct', 'pct_requester_wait_time_sla_tpt_tickets_adherence', 'zd_tpt'],
    ['zd_tickets_with_csat_higher_than_4_pct', 'pct_csat_score_positive', 'zd_csat'],
    ['odp_total_number_of_eor', 'total_eor_payroll_cycles', 'odp_eor_cycles'],
    ['odp_total_number_of_gp', 'total_gp_payroll_cycles', 'odp_gp_cycles'],
    ['total_number_of_eor_ees_handled_per_prm', 'eor_ees_per_prm', 'eor_ees_by_prm'],
    ['total_number_of_gp_ees_handled_per_prm', 'gp_ees_per_prm', 'gp_ees_by_prm'],
    ['total_number_of_risk_events', 'total_jira_risks', 'jira_risks']
] %} --list of kpis to compare

with submissions as (
    select *
    from {{ ref('int_slack_deel__centralized_payroll_reporting') }}
),

country_assignments_activity as (
    select *
    from {{ ref('int_country_assignments_activity') }}
),

prms_capacity as (
    select *
    from {{ ref('fact_prms_capacity_per_country_activity') }}
),

contracts_activity as (
    select
        date_trunc('week', ca.date) as contracts_activity_week,
        ca.employment_country as country_code,
        count(distinct case when ca.contract_type_group = 'gp' then ca.contract_id end) as total_active_contracts_gp,
        count(distinct case when ca.contract_type_group = 'eor' then ca.contract_id end) as total_active_contracts_eor
    from {{ ref('fact_contracts_activity') }} as ca
    where
        (ca.contract_type_group) in ('eor', 'gp')
        and (ca.is_active_on_date)
        and (ca.eor_is_internal is null or ca.eor_is_internal = false)
        and date_trunc('week', ca.date) >= {{ reporting_start_week }}
    group by 1, 2
),

zendesk__country_tickets as (-- Extracts Zendesk ticket information for payroll-related tickets,
    select
        t.ticket_id,
        t.created_at,
        thf.solved as solved_at,
        initcap(replace(t.employee_country, '_', ' ')) as country,
        sr.csat_score,
        t.next_reply_time_sla_breaches,
        t.first_reply_time_sla_instances,
        t.next_reply_time_sla_instances,
        t.requester_wait_time_sla_instances,
        t.was_first_reply_time_sla_breached,
        t.was_requester_wait_time_sla_breached

    from {{ ref('zendesk_support_deel__tickets') }} as t
        left join {{ ref('zendesk_support_deel__groups') }} as g
            on t.group_id = g.group_id
        left join {{ ref('zendesk_support_deel__tickets_history_fact') }} as thf
            on t.ticket_id = thf.ticket_id
        left join {{ ref('zendesk_support_deel__satisfaction_rating') }} as sr
            on t.ticket_id = sr.ticket_id
    where (t.custom_root_cause_support not in (
        'other__random/spam__random/spam',
        'l1_voicemail__spam',
        'platform__account_log_in__2fa__authenticator_app',
        'other__duplicate_conversation__duplicate_conversation'
    )
    or t.custom_root_cause_support is null)
    and g.group_category = 'Payroll'
    and thf.solved >= {{ reporting_start_week }}
),

odp_eor_cycles as (-- Summarizes off-cycle payroll events for EOR (Employer of Record) by country and week.
    select
        date_trunc('week', cycle_closed_at) as odp_eor_cycle_closed_week,
        employment_country as country_code,
        count(distinct payroll_event_id) as total_eor_payroll_cycles
    from {{ ref('eor_offcycle_payroll_requests') }}
    where
        date_trunc('week', cycle_closed_at) >= {{ reporting_start_week }}
        --and employment_country = 'FR'
        and payroll_event_state = 'CLOSED'
    group by 1, 2
),

odp_gp_cycles as (  -- Summarizes off-cycle payroll events for GP (Global Payroll) by country and week.
    select
        date_trunc('week', gp.cycle_end_date) as odp_gp_cycle_end_week,
        ee.country_code,
        count(distinct gp.payroll_event_id) as total_gp_payroll_cycles
    from {{ ref('fact_offcycle_payroll_requests') }} as gp
        left join {{ ref('dim_payroll_entities') }} as ee
            on gp.payroll_legal_entity_id = ee.payroll_legal_entity_id
    where
        date_trunc('week', gp.cycle_end_date) >= {{ reporting_start_week }}
        and gp.experience_type = 'GP'
        and gp.cycle_action_state = 'COMPLETE'
    group by 1, 2
),

contracts_active as (    -- Calculates weekly active contracts (EOR and GP) by country and PRM capacity
    select
        ca.contracts_activity_week,
        ca.country_code,
        ca.total_active_contracts_gp,
        ca.total_active_contracts_eor,
        round(sum(prm_capacity_per_country), 2) as prm_capacity_per_country

    from contracts_activity as ca
        left join country_assignments_activity as co
            on
                ca.country_code = co.country_code
                and ca.contracts_activity_week = co.calendar_activity_date
        left join prms_capacity as prm
            on
                co.admin_profile_id = prm.admin_profile_id
                and ca.contracts_activity_week = prm.calendar_activity_date
                and ca.contracts_activity_week = co.calendar_activity_date
    group by all
),

jira_country_risks as (-- Aggregates Jira risk events for payroll by country and week, focusing on specific project keys and incident types.
    select
        date_trunc('week', i.created_at) as issues_created_week,
        c.country as country_name,
        count(distinct i.issue_id) as total_jira_risks
    from {{ ref('int_jira_deel__issues') }} as i
        left join {{ ref('dim_jira_issue_countries') }} as c -- Chore: create an int layer for dim_jira_issue_countries
            on i.issue_id = c.issue_id
    where
        i.project_key = 'RR'
        and i.issue_type = 'Submit a request or incident'
        and i.rr_team like 'Payroll%'
        and date_trunc('week', i.created_at) >= {{ reporting_start_week }}
    group by all
),

zd_kpis_by_created_week as (-- Computes SLA adherence metrics for Zendesk tickets grouped by week of creation.
    select
        date_trunc('week', t.created_at) as tickets_created_week,
        t.country as country_name,
        round(
            100
            - (
                1.00
                * (count(distinct case when t.was_first_reply_time_sla_breached then t.ticket_id end))
                / nullif(count(distinct case when t.first_reply_time_sla_instances > 0 then t.ticket_id end), 0)
                * 100
            ),
            2
        ) as tickets_pct_first_reply_time_sla_tickets_adherence,
        round(
            100 - (1.00 * coalesce(sum(t.next_reply_time_sla_breaches), 0) / nullif(coalesce(sum(t.next_reply_time_sla_instances), 0), 0) * 100), 2
        ) as tickets_pct_next_reply_time_sla_instances_adherence
    from
        zendesk__country_tickets as t
    group by 1, 2
),

zd_kpis_by_solved_week as (-- Computes SLA adherence and CSAT metrics for Zendesk tickets grouped by week of resolution.
    select
        date_trunc('week', t.solved_at) as tickets_solved_week,
        t.country as country_name,
        count(*) as tickets_total_solved,
        round(100 - (
            1.00 * count(distinct case when t.was_requester_wait_time_sla_breached then t.ticket_id end)
            / nullif(count(distinct case when (t.requester_wait_time_sla_instances > 0) then t.ticket_id end), 0) * 100
        ), 2) as pct_requester_wait_time_sla_tpt_tickets_adherence,
        round(
            count(distinct case when t.csat_score in ('4', '5') then t.ticket_id end)
            / nullif(coalesce(sum(case when t.csat_score is not null then 1 else 0 end), 0), 0) * 100, 2
        ) as pct_csat_score_positive
    from
        zendesk__country_tickets as t
    group by 1, 2
),

final as (
    select

        -- IDs
        s.submission_id,

        -- Strings
        s.country_name,
        s.country_code,
        s.weekly_highlights,
        s.weekly_lowlights,
        s.brief_summary_of_the_risk_root_cause,
        s.assigned_prm_emails,
        s.assigned_regional_leads_list,
        s.assigned_team_leads_list,

        -- Numerics
        s.zd_total_tickets_resolved,
        s.zd_frt_pct,
        s.zd_nrt_pct,
        s.zd_tpt_solved_within_24hs_pct,
        s.zd_tickets_with_csat_higher_than_4_pct,
        s.odp_total_number_of_eor,
        s.odp_total_number_of_gp,
        s.total_number_of_eor_ees_handled_per_prm,
        s.total_number_of_gp_ees_handled_per_prm,
        s.total_number_of_risk_events,


        coalesce(eor.total_eor_payroll_cycles, 0) as total_eor_payroll_cycles,
        coalesce(gp.total_gp_payroll_cycles, 0) as total_gp_payroll_cycles,

        coalesce(zds.pct_csat_score_positive, 0) as pct_csat_score_positive,
        coalesce(zds.tickets_total_solved, 0) as tickets_total_solved,
        coalesce(zds.pct_requester_wait_time_sla_tpt_tickets_adherence, 0) as pct_requester_wait_time_sla_tpt_tickets_adherence,
        coalesce(zdc.tickets_pct_first_reply_time_sla_tickets_adherence, 0) as tickets_pct_first_reply_time_sla_tickets_adherence,
        coalesce(zdc.tickets_pct_next_reply_time_sla_instances_adherence, 0) as tickets_pct_next_reply_time_sla_instances_adherence,

        coalesce(jira.total_jira_risks, 0) as total_jira_risks,

        coalesce(ca.total_active_contracts_eor, 0) as total_active_contracts_eor,
        coalesce(ca.total_active_contracts_gp, 0) as total_active_contracts_gp,
        coalesce(ca.prm_capacity_per_country, 0) as prm_capacity_per_country,

        round(coalesce(ca.total_active_contracts_eor / nullif(ca.prm_capacity_per_country, 0), 0), 2) as eor_ees_per_prm,
        round(coalesce(ca.total_active_contracts_gp / nullif(ca.prm_capacity_per_country, 0), 0), 2) as gp_ees_per_prm,

        -- Calculates the diff between the submitted number and calculated number SOT
        {% for row in kpis_to_compare %}
            round(({{ row[0] }} - coalesce({{ row[1] }}, 0)), 2) as {{ row[2] }}_delta,
        {% endfor %}

        -- Booleans
        --Calculates if the diff between the submitted number and calculated number SOT exceeds 3%
        {% for row in kpis_to_compare %}
            iff(
                abs({{ row[0] }} - coalesce({{ row[1] }}, 0))
                > (coalesce({{ row[1] }}, 0) * 0.03),
                true,
                false
            ) as is_{{ row[2] }}_delta_above_threshold,
        {% endfor %}

        {#Flag if any is_{{ row[2] }}_delta_above_threshold is true#}
        iff(
            {% for row in kpis_to_compare %}
                is_{{ row[2] }}_delta_above_threshold {% if not loop.last %} or {% endif %}
            {% endfor %}
            , true, false --noqa
        ) as is_any_delta_above_threshold,


        iff(dayofweek(s.reporting_created_at) > 3, true, false) as is_reporting_submission_late,

        {#Count the total number of true values in is_{{ row[2] }}_delta_above_threshold#}
        (
            {% for row in kpis_to_compare %}
                case when is_{{ row[2] }}_delta_above_threshold then 1 else 0 end
                {% if not loop.last %} + {% endif %}
            {% endfor %}
        ) as total_cases_delta_above_threshold,

        -- Dates


        -- Timestamps
        s.submission_week,
        s.reporting_created_at


        -- JSON

    from
        submissions as s
        left join odp_eor_cycles as eor
            on
                s.country_code = eor.country_code
                and s.submission_week = eor.odp_eor_cycle_closed_week
        left join odp_gp_cycles as gp
            on
                s.country_code = gp.country_code
                and s.submission_week = gp.odp_gp_cycle_end_week
        left join jira_country_risks as jira
            on
                s.country_name = jira.country_name
                and s.submission_week = jira.issues_created_week
        left join zd_kpis_by_created_week as zdc
            on
                s.country_name = zdc.country_name
                and s.submission_week = zdc.tickets_created_week
        left join zd_kpis_by_solved_week as zds
            on
                s.country_name = zds.country_name
                and s.submission_week = zds.tickets_solved_week
        left join contracts_active as ca
            on
                s.country_code = ca.country_code
                and s.submission_week = ca.contracts_activity_week

)

select *
from final
