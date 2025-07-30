-- rpt_payroll_complexity_by_entity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['bi_daily']
) }}

with third_parties as (
    select
        legal_entity_id,
        count(distinct third_party_id) as count_third_parties
    from {{ ref('dim_third_parties') }}
    where third_party_type = 'EXTERNAL'
    group by legal_entity_id
),

contracts as (
    select
        ca.client_legal_entity_id as legal_entity_id,
        date_trunc(month, ca.date) as activity_month,
        count(
            distinct case
                when date_trunc(month, dc.activated_at) = date_trunc(month, ca.date)
                    then ca.contract_oid
            end
        ) as count_starter_leaver,
        count(distinct ca.contract_oid) as count_contracts_month
    from {{ ref('fact_contracts_activity') }} as ca
        inner join {{ ref('dim_contracts') }} as dc
            on ca.contract_oid = dc.contract_oid
    where
        ca.contract_type_main = 'gp'
        -- day we started having assignment data
        and ca.date >= '2024-10-01'
    group by ca.client_legal_entity_id, date_trunc(month, ca.date)
),

dim_gp as (
    select
        gp.payroll_legal_entity_id,
        gp.organization_id,
        gp.cycle_type,
        gp.legal_entity_name,
        gp.country_code,
        gp.payment_method,
        case
            when gp.count_customer_deliverables <= 1 then 1
            when gp.count_customer_deliverables < 5 then 2
            when gp.count_customer_deliverables < 10 then 3
            when gp.count_customer_deliverables < 15 then 4
            else 5
        end as deliverables_points,
        case
            when gp.cycle_type = 'WEEKLY' then 5
            when gp.cycle_type = 'BIWEEKLY' then 4
            when gp.cycle_type = 'MONTHLY' then 2
            when gp.cycle_type = 'BIMONTHLY' then 1
            else 0
        end as frequency_points,
        case
            when datediff(month, gp.first_regular_payroll_approved_at, current_date) <= 1 then 5
            when datediff(month, gp.first_regular_payroll_approved_at, current_date) <= 3 then 3
            else 1
        end as tenure_complexity_points,
        case
            when tp.count_third_parties >= 101 then 5
            when tp.count_third_parties >= 21 then 4
            when tp.count_third_parties >= 10 then 3
            when tp.count_third_parties >= 3 then 2
            when tp.count_third_parties >= 1 then 1
            else 0
        end as third_party_points
    from {{ ref('dim_gp_entities') }} as gp
        left join third_parties as tp
            on gp.payroll_legal_entity_id = tp.legal_entity_id
    where gp.first_regular_payroll_cycle_completed_at is not null
),

count_off_cycles as (
    select
        payroll_legal_entity_id,
        date_trunc(month, cycle_start_date) as cycle_month,
        count(distinct payroll_event_id) as count_off_cycles
    from {{ ref('fact_payroll_cycles') }}
    where payroll_event_type = 'OFFCYCLE'
    group by payroll_legal_entity_id, date_trunc(month, cycle_start_date)
),

agg_cycle as (
    select
        pc.payroll_event_id,
        count(distinct case when ps.payslip_status = 'published' then ps.payslip_id end) as count_published_payslips,
        count(distinct ea.admin_profile_id) as count_prm_assigned
    from {{ ref('fact_payroll_cycles') }} as pc
        left join {{ ref('fact_payslips') }} as ps
            on pc.payroll_event_id = ps.payroll_event_external_id
        left join {{ ref('int_entity_assignments_activity') }} as ea
            on
                pc.payroll_legal_entity_id = ea.legal_entity_id
                and pc.cycle_end_date = ea.calendar_activity_date
                and ea.assigned_role in ('PRM', 'GP PRM')
    group by pc.payroll_event_id
),

payslips as (
    select distinct
        pc.payroll_event_id,
        pc.cycle_start_date,
        pc.cycle_end_date,
        pc.payroll_legal_entity_id,
        pc.payroll_legal_entity_country_code,
        pc.cycle_state,
        pc.cycle_action_state,
        ea.assigned_user_id,
        ea.assigned_email,
        ea.assigned_full_name,
        ac.count_published_payslips,
        ac.count_prm_assigned,
        ac.count_published_payslips / nullif(ac.count_prm_assigned, 0) as count_payslips_per_prm,
        1 / nullif(ac.count_prm_assigned, 0) as count_cycles_per_prm
    from {{ ref('fact_payroll_cycles') }} as pc
        left join {{ ref('int_entity_assignments_activity') }} as ea
            on
                pc.payroll_legal_entity_id = ea.legal_entity_id
                and pc.cycle_end_date = ea.calendar_activity_date
                and ea.assigned_role in ('PRM', 'GP PRM')
        left join agg_cycle as ac
            on pc.payroll_event_id = ac.payroll_event_id
    where
        pc.payroll_event_type = 'REGULAR'
        and pc.cycle_action_state = 'COMPLETE'
        -- day we started having assignment data
        and pc.cycle_start_date >= '2024-10-01'
        and pc.first_payslip_published_at is not null
),

ps_agg as (
    select
        date_trunc(month, cycle_start_date) as ps_month,
        payroll_legal_entity_id,
        sum(count_payslips_per_prm) as count_payslips_per_prm,
        sum(count_cycles_per_prm) as count_cycles_per_prm,
        listagg(distinct assigned_email, ', ') as assigned_email_list
    from payslips
    group by date_trunc(month, cycle_start_date), payroll_legal_entity_id
)

select
    {{ dbt_utils.generate_surrogate_key(['c.legal_entity_id','c.activity_month']) }} as unique_key,
    c.legal_entity_id,
    c.activity_month,
    c.count_starter_leaver,
    c.count_contracts_month,
    g.payroll_legal_entity_id,
    g.organization_id,
    g.cycle_type,
    g.legal_entity_name,
    g.country_code,
    g.payment_method,
    g.deliverables_points,
    g.frequency_points,
    g.tenure_complexity_points,
    g.third_party_points,
    oc.count_off_cycles,
    ps.count_payslips_per_prm,
    ps.count_cycles_per_prm,
    ps.assigned_email_list
from contracts as c
    inner join dim_gp as g
        on c.legal_entity_id = g.payroll_legal_entity_id
    left join count_off_cycles as oc
        on
            c.legal_entity_id = oc.payroll_legal_entity_id
            and c.activity_month = oc.cycle_month
    left join ps_agg as ps
        on
            c.legal_entity_id = ps.payroll_legal_entity_id
            and c.activity_month = ps.ps_month
