{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with contracts as (
    select
        ca.date as active_date,
        date_trunc('month', ca.date) as active_month,
        ca.contract_id,
        ca.contract_oid,
        c.activated_at::date as start_date,
        c.deactivated_at::date as end_date,
        ca.status,
        ca.country,
        ca.admin_dash_link,
        et.annualized_compensation_estimated as salary,
        et.compensation_currency as salary_currency,
        ca.contract_type_main,
        case when ca.contract_type_main = 'eor' then 'DEEL' else gpe.payment_method end as payment_method_adj
    from {{ ref('int_contract_activity_daily') }} as ca
        left join {{ ref('int_employment_terms') }} as et
            on ca.contract_id = et.contract_id
        left join {{ ref('dim_gp_entities') }} as gpe
            on ca.client_legal_entity_id = gpe.payroll_legal_entity_id
        left join {{ ref('dim_contracts') }} as c
            on ca.contract_oid = c.contract_oid
    where
        ca.is_active_on_date = true
        and ca.contract_type_main in ('eor', 'gp')
        and ca.is_hourly_compensation = false
        and ca.activated_at is not null
        and et.is_active_employment_term = true
        and date_trunc('month', ca.date) >= dateadd('month', -7, date_trunc(month, current_date()))
        and payment_method_adj = 'DEEL'

),

days_in_month as (
    select
        date_trunc('month', date) as month,
        count(distinct date) as days_in_month
    from {{ ref('dim_date') }}
    group by 1
),

salary_change_log as (
    select
        employment_term_effective_date,
        iff(
            lead(employment_term_effective_date, 1) over (partition by contract_oid order by employment_term_effective_date) is null,
            current_date() + 365 * 50,
            lead(employment_term_effective_date, 1) over (partition by contract_oid order by employment_term_effective_date)
        ) as employment_term_effective_date_end,
        contract_id,
        contract_oid,
        compensation_currency,
        annualized_compensation_estimated as cl_annual_salary,
        compensation_rate
    from {{ ref('int_employment_terms') }}
    where contract_type_main in ('eor', 'gp')
    qualify employment_term_effective_date_end != employment_term_effective_date
),

contracts_salary_change_joined as (
    select
        cj.active_date,
        cj.active_month,
        cj.contract_id,
        cj.contract_oid,
        cj.start_date,
        cj.end_date,
        cj.status,
        cj.country,
        cj.admin_dash_link,
        cj.salary,
        cj.salary_currency,
        cj.contract_type_main,
        scl.employment_term_effective_date,
        scl.employment_term_effective_date_end,
        scl.cl_annual_salary
    from contracts as cj
        left join salary_change_log as scl
            on cj.contract_oid = scl.contract_oid
    where
        cj.active_date >= scl.employment_term_effective_date
        and cj.active_date < scl.employment_term_effective_date_end
),



contracts_final as (
    select
        cj.active_month,
        cj.active_date,
        cj.contract_id,
        cj.contract_oid,
        cj.start_date,
        cj.end_date,
        cj.status,
        cj.country,
        cj.admin_dash_link,
        cj.salary,
        cj.salary_currency,
        cj.cl_annual_salary,
        cj.contract_type_main,
        m.days_in_month as days_in_month,
        count(cj.active_date) over (partition by cj.contract_oid, cj.active_month) as cnt_active_days
    from contracts_salary_change_joined as cj
        left join days_in_month as m
            on cj.active_month = m.month
),

g2n_report_items as (
    select
        i.contract_oid,
        r.payroll_event_external_id,
        i.base_salary,
        i.gross_pay,
        i.net_pay
    from {{ ref('gross_to_net_payroll_report_items') }} as i
        left join {{ ref('gross_to_net_payroll_reports') }} as r
            on i.g2n_report_id = r.g2n_report_id
    where r.g2n_deleted_at is null
),

payroll_processing as (
    select
        pp.contract_oid,
        pp.contract_id,
        pc.expected_pay_date,
        pp.cycle_start_date,
        pp.cycle_end_date,
        pp.payroll_event_id,
        pp.payroll_legal_entity_country_code as country,
        coalesce(pp.base_salary, i.base_salary) as base_salary,
        case when pp.gross_pay = 0 then coalesce(pp.base_salary, i.base_salary) else coalesce(pp.gross_pay, i.gross_pay) end as gross_pay,
        case when pp.gross_pay = 0 then 0 else coalesce(pp.gross_pay, i.gross_pay) end - coalesce(pp.base_salary, i.base_salary) as bonuses_gross_pay,
        coalesce(pp.net_pay, i.net_pay) as net_pay
    from {{ ref('fact_payroll_processing') }} as pp
        left join {{ ref('fact_payroll_cycles') }} as pc
            on pp.payroll_event_id = pc.payroll_event_id
        left join g2n_report_items as i
            on pp.contract_oid = i.contract_oid and pp.payroll_event_id = i.payroll_event_external_id
    where
        pp.contract_type_main in ('gp', 'eor')
        and pp.payroll_event_type = 'REGULAR'
),

contract_tax_rate as (
    select
        contract_oid,
        country,
        median(1 - net_pay / gross_pay) as median_tax_rate_per_contract
    from payroll_processing
    where gross_pay > 0 and net_pay <= gross_pay
    group by all
),


country_tax_rate as (
    select
        country,
        max(1 - net_pay / gross_pay) as max_tax_rate,
        min(1 - net_pay / gross_pay) as min_tax_rate,
        case when country = 'AE' then 0 else median(1 - net_pay / gross_pay) end as median_tax_rate,
        avg(1 - net_pay / gross_pay) as avg_tax_rate
    from payroll_processing
    where gross_pay > 0 and net_pay < gross_pay
    group by all
),


bonuses_per_contract as (
    select
        contract_oid,
        avg(gross_pay - base_salary) as median_bonus
    from payroll_processing
    where gross_pay > 0
    group by all
    having median_bonus >= 0
),


final_predict as (
    select
        f.active_month,
        f.active_date,
        f.contract_id,
        f.contract_oid,
        f.start_date,
        f.end_date,
        f.status,
        f.country,
        f.admin_dash_link,
        f.salary,
        f.salary_currency,
        f.cl_annual_salary,
        f.contract_type_main,
        f.days_in_month,
        f.cnt_active_days,
        coalesce(pp.expected_pay_date, f.active_month) as expected_pay_date,
        pp.cycle_start_date,
        pp.cycle_end_date,
        pp.payroll_event_id,
        f.cl_annual_salary / 12 / f.days_in_month as base_salary_predict,
        pp.base_salary / datediff('d', pp.cycle_start_date, pp.cycle_end_date) as base_salary_fact,
        base_salary_predict + (coalesce(bonuses_per_contract.median_bonus, 0) / f.days_in_month) as gross_pay_predict,
        pp.gross_pay / datediff('d', pp.cycle_start_date, pp.cycle_end_date) as gross_pay_fact,
        gross_pay_predict * (1 - coalesce(contract_tax_rate.median_tax_rate_per_contract, country_tax_rate.median_tax_rate)) as net_pay_predict,
        pp.net_pay / datediff('d', pp.cycle_start_date, pp.cycle_end_date) as net_pay_fact,
        gross_pay_predict - net_pay_predict as liabilities_predict,
        gross_pay_fact - net_pay_fact as liabilities_fact
    from contracts_final as f
        left join payroll_processing as pp
            on
                f.contract_oid = pp.contract_oid
                and f.active_date >= pp.cycle_start_date
                and f.active_date <= pp.cycle_end_date
        left join contract_tax_rate
            on f.contract_oid = contract_tax_rate.contract_oid
        left join country_tax_rate
            on f.country = country_tax_rate.country
        left join bonuses_per_contract
            on f.contract_oid = bonuses_per_contract.contract_oid
)


select
    {{ dbt_utils.generate_surrogate_key(['fp.contract_oid', 'fp.expected_pay_date', 'fp.active_month', 'fp.payroll_event_id']) }} as unique_key,
    c.payroll_legal_entity_id as legal_entity_id,
    c.organization_id,
    fp.expected_pay_date::date as salary_expected_pay_date,
    fp.active_month,
    last_day(fp.active_month) as liability_expected_pay_date,
    fp.contract_id,
    fp.contract_oid,
    fp.start_date,
    fp.end_date,
    fp.country,
    fp.salary_currency,
    fp.admin_dash_link,
    fp.contract_type_main,
    sum(fp.base_salary_predict) as base_salary_predict,
    sum(fp.base_salary_fact) as base_salary_fact,
    sum(fp.gross_pay_predict) as gross_pay_predict,
    sum(fp.gross_pay_fact) as gross_pay_fact,
    sum(fp.net_pay_predict) as net_pay_predict,
    sum(fp.net_pay_fact) as net_pay_fact,
    sum(fp.liabilities_predict) as liabilities_predict,
    sum(fp.liabilities_fact) as liabilities_fact
from final_predict as fp
    left join {{ ref('int_contracts') }} as c
        on fp.contract_id = c.contract_id
group by all
order by 1, 2, 3
