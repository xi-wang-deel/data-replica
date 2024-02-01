-- rpt_payroll_efficiency_detail.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'unique_key',
    tags = ['hourly'],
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
        '2024-01-01' as prms_month,
        country_code,
        count(distinct deel_work_email) as count_prms
    from {{ ref('dim_master_country_teams') }}
    where
        manager_type in ('prm', 'prm_backup')
        and deel_work_email != ''
    group by all

    union all

    select
        date_trunc(month, data_ingested_at::date) as prms_month,
        country_code,
        count(distinct deel_work_email) as count_prms
    from {{ ref('dim_master_country_teams') }}
    where
        manager_type in ('prm', 'prm_backup')
        and deel_work_email != ''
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

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['ac.activity_month','ac.country_code']) }} as unique_key,
        ac.activity_month as date_month,
        ac.country_code,
        ac.count_gp_active_contracts,
        ac.count_eor_active_contracts,
        p.count_gp_payslips,
        p.count_eor_payslips,
        prms.count_prms
    from active_contracts as ac
        left join prms
            on
                ac.activity_month = prms.prms_month
                and ac.country_code = prms.country_code
        left join published_payslips as p
            on
                ac.activity_month = p.payslip_month
                and ac.country_code = p.country_code
    where
        ac.activity_month >= '2023-01-01'
        and ac.activity_month <= current_date()
)

select *
from final
