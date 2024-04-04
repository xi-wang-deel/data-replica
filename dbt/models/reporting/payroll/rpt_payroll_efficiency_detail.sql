-- rpt_payroll_efficiency_detail.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'unique_key',
    tags = ['bi_daily'],
) }}

with active_contracts as (
    select
        date_trunc(month, date) as activity_month,
        coalesce(employment_country, country) as country_code,
        count(distinct case when contract_type_main = 'gp' then contract_id end) as count_gp_active_contracts,
        count(distinct case when contract_type_main = 'eor' then contract_id end) as count_eor_active_contracts
    from {{ ref('fact_contracts_activity') }}
    where
        contract_type_main in ('gp', 'eor')
    group by all
),

prms as (
    select
        date_trunc('month', ingested_date) as prm_month,
        country_code,
        manager_type,
        deel_work_email
    from {{ ref('int_prm_cfm_countries') }}
    where
        --prm_backup will be included when checking prm tickets but not in efficiency calculation
        manager_type in ('prm', 'prm_backup')
        and deel_work_email != 'country_without_prm'
    -- selects 1 prm record per month and country with the most recent ingested_date
    qualify row_number() over (partition by prm_month, country_code, deel_work_email order by ingested_date desc) = 1
),

prms_agg as (
    select
        prm_month,
        country_code,
        count(distinct deel_work_email) as count_prms
    from prms
    where
        --exclude prm_backup for efficiency calculation
        manager_type in ('prm')
    group by all
),

published_payslips as (
    select
        date_trunc('month', fp.cycle_start) as payslip_month,
        coalesce(dc.employment_country, dc.country) as country_code,
        count(distinct case when fp.payslip_type = 'Global Payroll' then fp.payslip_id end) as count_gp_payslips,
        count(distinct case when fp.payslip_type = 'EOR' then fp.payslip_id end) as count_eor_payslips
    from {{ ref('fact_payslips') }} as fp
        left join {{ ref('dim_contracts') }} as dc
            on fp.contract_oid = dc.contract_oid
    where
        fp.status = 'published'
    group by all
),

--current months active contract numbers
active_contracts_current as (
    select
        activity_month,
        country_code,
        (count_eor_active_contracts + count_gp_active_contracts) as count_eor_gp_active_contracts_current
    from
        active_contracts
    -- selects 1 activity_month per country with the most recent activity_month
    qualify row_number() over (partition by country_code order by activity_month desc) = 1
),

is_gp_active as (
    select
        alpha_2 as country_code,
        gp_enabled_at::date as gp_enabled_date
    from
        {{ ref('dim_gp_countries') }}
    where
        gp_country_status = 'active'
),

is_payroll_software_inhouse as (
    select distinct
        case
            when ji.issue_summary = 'South Korea' then 'KR'
            when ji.issue_summary = 'Czech Republic' then 'CZ'
            else c.alpha_2
        end as country_code
    from {{ ref('fact_jira_issues') }} as ji
        left join {{ ref('dim_jira_boards') }} as jb
            on ji.issue_id = jb.issue_id
        left join {{ ref('dim_country') }} as c
            on ji.issue_summary = c.name
    where
        ji.project_name = 'Program: Payroll Software Integrations & Selection'
        and jb.board_name = 'Payroll Software Tracker'
        and ji.status_name in ('Country Live')
),

country_maturity as (
    select distinct
        ac.country_code,
        case
            when
                ac.count_eor_gp_active_contracts_current >= 600
                and prms_agg.count_prms >= 2
                then 'mature'
            when
                ac.count_eor_gp_active_contracts_current >= 120
                and ips.country_code is not null --is_payroll_software_in_house
                and gp.country_code is not null --is_gp_active
                then 'growing'
            else 'not-mature'
        end as country_maturity,
        ips.country_code is not null as is_payroll_software_in_house,
        gp.country_code is not null as is_gp_active
    from active_contracts_current as ac
        left join is_gp_active as gp
            on ac.country_code = gp.country_code
        left join is_payroll_software_inhouse as ips
            on ac.country_code = ips.country_code
        left join prms_agg
            on
                ac.country_code = prms_agg.country_code
                --use previous month prm_count for country maturity calculation
                and add_months(ac.activity_month, -1) = prms_agg.prm_month
),

--most common cycle type per month in each country
common_e2e_cycle as (
    select
        date_trunc('month', pc.cycle_start_date) as cycle_month,
        pe.country_code,
        pc.cycle_type as common_cycle_type,
        --indicator of the number of cycles per month
        --used to estimate the number of payslips to expect
        case
            when pc.cycle_type = 'MONTHLY' then 1
            when pc.cycle_type = 'BIMONTHLY' then 2
            when pc.cycle_type = 'BIWEEKLY' then 2.16
        end as count_cycles_per_month,
        count(distinct pc.payroll_legal_entity_id) as entity_count
    from
        {{ ref('fact_payroll_cycles') }} as pc
        left join {{ ref('dim_payroll_entities') }} as pe
            on pc.payroll_legal_entity_id = pe.payroll_legal_entity_id
    where
        pc.experience_type in ('EOR', 'GP')
    group by all
    --selects the cycle type used by most entities in each contry and month
    qualify row_number() over (partition by cycle_month, pe.country_code order by entity_count desc) = 1
),

prm_tickets as (
    select distinct
        date_trunc('month', tickets.created_at::date) as ticket_month,
        assignee.email,
        tickets.ticket_id,
        datediff(day, tickets.created_at, history.solved) as day_to_solve
    from {{ ref('zendesk_support_deel__tickets') }} as tickets
        left join {{ ref('zendesk_support_deel__users') }} as assignee
            on tickets.assignee_id = assignee.user_id
        left join {{ ref('zendesk_support_deel__groups') }} as groups
            on tickets.group_id = groups.group_id
        left join {{ ref('zendesk_support_deel__tickets_history_fact') }} as history
            on tickets.ticket_id = history.ticket_id
    where
        tickets.tags_escalated_from_support = true --has_tags_escalated_from_support is Yes
        and groups.group_category = 'Payroll'
),

prm_tickets_country as (
    select
        prm_tickets.ticket_month,
        prms.country_code,
        count(distinct prm_tickets.ticket_id) as ticket_count,
        sum(prm_tickets.day_to_solve) as sum_days_to_solve
    from prm_tickets
        inner join prms
            on
                prm_tickets.email = prms.deel_work_email
                and prm_tickets.ticket_month = prms.prm_month
    group by all
),

active_entities as (
    --active eor & gp entities per month and country
    select
        date_trunc(month, ae.date) as activity_month,
        pe.country_code,
        count(distinct ae.payroll_legal_entity_id) as count_active_eor_gp_entities
    from {{ ref('fact_payroll_entities_activity') }} as ae
        left join {{ ref('dim_payroll_entities') }} as pe
            on ae.payroll_legal_entity_id = pe.payroll_legal_entity_id
    where
        ae.experience_type in ('GP', 'EOR')
    group by all
),

payroll_cycles as (
    --payroll cycle count by country and month
    select
        date_trunc(month, pc.cycle_start_date) as cycle_start_month,
        pe.country_code,
        count(distinct pc.payroll_event_id) as count_eor_gp_payroll_cycles
    from {{ ref('fact_payroll_cycles') }} as pc
        left join {{ ref('dim_payroll_entities') }} as pe
            on pc.payroll_legal_entity_id = pe.payroll_legal_entity_id
    where
        pc.experience_type in ('EOR', 'GP')
        --excludes future cycles
        and pc.cycle_start_date <= current_date()
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['ac.activity_month','ac.country_code']) }} as unique_key,
        ac.activity_month as date_month,
        ac.country_code,
        ac.count_gp_active_contracts,
        ac.count_eor_active_contracts,
        p.count_gp_payslips,
        p.count_eor_payslips,
        prms_agg.count_prms,
        cm.country_maturity,
        cm.is_payroll_software_in_house,
        cm.is_gp_active,
        cec.common_cycle_type,
        cec.count_cycles_per_month,
        ptc.ticket_count,
        ptc.sum_days_to_solve,
        ae.count_active_eor_gp_entities,
        pc.count_eor_gp_payroll_cycles,

        --previous month numbers
        lag(prms_agg.count_prms, 1) over (partition by ac.country_code order by ac.activity_month) as prev_count_prms,
        lag(p.count_gp_payslips, 1) over (partition by ac.country_code order by ac.activity_month) as prev_count_gp_payslips,
        lag(p.count_eor_payslips, 1) over (partition by ac.country_code order by ac.activity_month) as prev_count_eor_payslips
    from active_contracts as ac
        left join prms_agg
            on
                ac.activity_month = prms_agg.prm_month
                and ac.country_code = prms_agg.country_code
        left join published_payslips as p
            on
                ac.activity_month = p.payslip_month
                and ac.country_code = p.country_code
        left join country_maturity as cm
            on ac.country_code = cm.country_code
        left join common_e2e_cycle as cec
            on
                ac.activity_month = cec.cycle_month
                and ac.country_code = cec.country_code
        left join prm_tickets_country as ptc
            on
                ac.activity_month = ptc.ticket_month
                and ac.country_code = ptc.country_code
        left join active_entities as ae
            on
                ac.activity_month = ae.activity_month
                and ac.country_code = ae.country_code
        left join payroll_cycles as pc
            on
                ac.activity_month = pc.cycle_start_month
                and ac.country_code = pc.country_code
    where
        ac.activity_month >= '2024-01-01'
        and ac.activity_month <= current_date()
)

select *
from final
