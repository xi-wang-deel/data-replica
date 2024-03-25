-- rpt_payroll_efficiency.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['bi_daily']
) }}

with dim_date as (
    select distinct date_trunc(month, date) as date_month
    from
        {{ ref('dim_date') }}
    where
        date >= '2023-01-01'
        and date <= current_date()
),

prms as (
    select *
    from {{ ref('int_deel_employees') }}
    where
        start_date is not null
        and is_prm = true
        and job_title not in (
            'Associate Director, Payroll Operations',
            'Lead Country Manager',
            'Lead Country Manager, Operations',
            'Manager, Payroll',
            'Manager, Payroll Operations',
            'Regional Manager, Payroll Operations',
            'Senior Payroll Executive',
            'Senior Executive, Payroll Services',
            'Senior Regional Operation Manager',
            'Team Leader - Payroll Services'
        )
),

prm_spine as (
    select
        d.date_month,
        count(distinct e.deel_work_email) as count_prms -- assumption deel_work_email unique per deeler
    from dim_date as d
        inner join prms as e
            on
                d.date_month between e.start_date and coalesce(e.end_date, current_date())
    where
        --used only for historical data: Jan - Dec 2023
        d.date_month <= '2023-12-01'
    group by all
),

active_contracts as (
    select
        date_trunc(month, date) as activity_month,
        count(distinct case when contract_type_main = 'gp' then contract_id end) as count_gp_active_contracts,
        count(distinct case when contract_type_main = 'eor' then contract_id end) as count_eor_active_contracts,
        count(distinct case when contract_type_main = 'peo' then contract_id end) as count_peo_active_contracts
    from {{ ref('fact_contracts_activity') }}
    where
        contract_type_main in ('gp', 'eor', 'peo')
    group by all
),

published_payslips as (
    select
        date_trunc('month', fp.cycle_start) as payslip_month,
        count(distinct case when fp.payslip_type = 'Global Payroll' then fp.payslip_id end) as count_gp_payslips,
        count(distinct case when fp.payslip_type = 'EOR' then fp.payslip_id end) as count_eor_payslips,
        count(distinct case when fp.payslip_type = 'PEO' then fp.payslip_id end) as count_peo_payslips
    from {{ ref('fact_payslips') }} as fp
    where
        fp.status = 'published'
    group by all
),

--prm based on the [Master] Country Teams V3: https://docs.google.com/spreadsheets/d/1sgePyFb5GdJG0ESrlJ5jXxQ_-m8djw1BRh9W8wwl_-U/edit#gid=824182807
--used for prm data on and after Jan 2024
int_prm as (
    select
        date_trunc('month', ingested_date) as prm_month,
        deel_work_email
    from {{ ref('int_prm_cfm_countries') }}
    where
        manager_type in ('prm')
        and deel_work_email != 'country_without_prm'
    -- selects 1 prm record per month with the most recent ingested_date
    qualify row_number() over (partition by prm_month, deel_work_email order by ingested_date desc) = 1
),

int_prm_agg as (
    select
        prm_month,
        count(distinct deel_work_email) as count_master_prms
    from int_prm
    group by prm_month
),

final as (
    select
        d.date_month,
        prm_spine.count_prms,
        prm_master.count_master_prms,
        ac.count_gp_active_contracts,
        ac.count_eor_active_contracts,
        p.count_gp_payslips,
        p.count_eor_payslips,
        --previous month numbers    
        lag(prm_master.count_master_prms, 1) over (order by d.date_month) as prev_count_master_prms,
        lag(p.count_gp_payslips, 1) over (order by d.date_month) as prev_count_gp_payslips,
        lag(p.count_eor_payslips, 1) over (order by d.date_month) as prev_count_eor_payslips

    from dim_date as d
        left join prm_spine
            on d.date_month = prm_spine.date_month
        left join active_contracts as ac
            on d.date_month = ac.activity_month
        left join published_payslips as p
            on d.date_month = p.payslip_month
        left join int_prm_agg as prm_master
            on d.date_month = prm_master.prm_month
)

select *
from final
