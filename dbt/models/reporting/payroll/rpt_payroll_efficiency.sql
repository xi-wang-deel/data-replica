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
    group by all
),

active_contracts as (
    select
        date_trunc(month, date) as activity_month,
        -- coalesce(employment_country, country) as country,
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
        -- coalesce(dc.employment_country, dc.country) as country_code,
        count(distinct case when fp.payslip_type = 'Global Payroll' then fp.payslip_id end) as count_gp_payslips,
        count(distinct case when fp.payslip_type = 'EOR' then fp.payslip_id end) as count_eor_payslips,
        count(distinct case when fp.payslip_type = 'PEO' then fp.payslip_id end) as count_peo_payslips
    from {{ ref('fact_payslips') }} as fp
        left join {{ ref('dim_contracts') }} as dc
            on fp.contract_oid = dc.contract_oid
    where
        fp.status = 'published'
    group by all
),

final as (
    select
        d.date_month,
        prm_spine.count_prms,
        ac.count_gp_active_contracts,
        ac.count_eor_active_contracts,
        p.count_gp_payslips,
        p.count_eor_payslips
    from dim_date as d
        left join prm_spine
            on d.date_month = prm_spine.date_month
        left join active_contracts as ac
            on d.date_month = ac.activity_month
        left join published_payslips as p
            on d.date_month = p.payslip_month
)

select *
from final
