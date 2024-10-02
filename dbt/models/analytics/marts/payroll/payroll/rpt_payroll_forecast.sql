{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with contracts as (
    select
        c.contract_id,
        c.contract_oid,
        case when c.contract_type_main = 'gp' then gpem.starter_cycle_start_date else c.start_date end as start_date,
        c.end_date,
        c.status,
        c.country,
        c.admin_dash_link,
        et.annualized_compensation_estimated as salary,
        et.compensation_currency as salary_currency,
        c.contract_type_main,
        case when c.contract_type_main = 'eor' then 'DEEL' else gpe.payment_method end as payment_method
    from {{ ref('int_contracts') }} as c
        left join {{ ref('int_employment_terms') }} as et
            on c.contract_id = et.contract_id
        left join {{ ref('dim_gp_entities') }} as gpe
            on c.client_legal_entity_id = gpe.payroll_legal_entity_id
        left join {{ ref('dim_gp_employments') }} as gpem
            on c.contract_oid = gpem.contract_oid
    where
        c.contract_type_main in ('eor', 'gp')
        and c.is_hourly_compensation = false
        and c.activated_at is not null
        and ((c.start_date <= c.end_date) or c.end_date is null)
        and et.is_active_employment_term = true
),

dim_date as (
    select date
    from {{ ref('dim_date') }}
    where date >= '2023-09-01' and date < date_trunc('month', current_date()) + 90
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


contracts_joined as (
    select
        dd.date as active_date,
        date_trunc('month', dd.date) as active_month,
        c.contract_id,
        c.contract_oid,
        c.start_date,
        c.end_date,
        c.status,
        c.country,
        c.admin_dash_link,
        c.salary,
        c.salary_currency,
        c.contract_type_main,
        iff(dd.date >= c.start_date and ((dd.date <= c.end_date) or c.end_date is null), 1, 0) as is_active_day
    from dim_date as dd
        cross join contracts as c
    where c.payment_method = 'DEEL'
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
        cj.is_active_day,
        scl.employment_term_effective_date,
        scl.employment_term_effective_date_end,
        scl.cl_annual_salary
    from contracts_joined as cj
        left join salary_change_log as scl
            on cj.contract_oid = scl.contract_oid
    where cj.active_date >= scl.employment_term_effective_date and cj.active_date < scl.employment_term_effective_date_end
),


payments as (
    select
        date_trunc('month', cycle_start_date::date) as month,
        contract_id,
        contract_oid,
        sum(base_salary) as base_salary_gross_pay,
        sum(case when gross_pay = 0 then base_salary else gross_pay end) as gross_pay,
        sum(case when gross_pay = 0 then base_salary else gross_pay end) - sum(base_salary) as bonuses_gross_pay,
        sum(net_pay) as net_pay
    from {{ ref('int_g2n_items_grouped_by_contracts') }}
    group by all
),

taxes as (
    select
        p.month,
        p.contract_id,
        p.contract_oid,
        c.country,
        c.start_date,
        c.end_date,
        p.gross_pay,
        p.net_pay,
        p.base_salary_gross_pay,
        1 - (p.net_pay / p.gross_pay) as tax_rate
    from payments as p
        left join {{ ref('int_contracts') }} as c
            on p.contract_id = c.contract_id
    where p.gross_pay != 0 and tax_rate >= 0 and tax_rate < 1
),


country_tax_rate as (
    select
        country,
        median(tax_rate) as country_tax_rate
    from taxes
    where
        1 = 1
        and date_trunc('month', start_date) != month
        and date_trunc('month', end_date) != month
        and base_salary_gross_pay = gross_pay
    group by 1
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
        cj.is_active_day,
        m.days_in_month as days_in_month,
        sum(cj.is_active_day) over (partition by cj.contract_oid, cj.active_month) as cnt_active_days
    from contracts_salary_change_joined as cj
        left join days_in_month as m
            on cj.active_month = m.month
),

final as (
    select
        cf.*,
        (cf.cl_annual_salary / 12) * (cf.is_active_day / cf.days_in_month) as base_salary_gross_monthly,
        iff(cf.cnt_active_days = 0, 0, p.base_salary_gross_pay * (cf.is_active_day / cf.cnt_active_days)) as base_salary_gross_pay_split
    from contracts_final as cf
        left join payments as p
            on cf.active_month = p.month and cf.contract_id = p.contract_id
),


final_by_month as (
    select
        active_month,
        contract_id,
        contract_oid,
        start_date,
        end_date,
        status,
        country,
        salary_currency,
        admin_dash_link,
        contract_type_main,
        sum(base_salary_gross_monthly) as base_salary_predict,
        sum(base_salary_gross_pay_split) as base_salary_fact
    from final
    group by all
),

final_by_month_cleaned as (
    select
        f.active_month,
        f.contract_id,
        f.contract_oid,
        f.start_date,
        f.end_date,
        f.status,
        f.country,
        t.country_tax_rate,
        f.salary_currency,
        f.admin_dash_link,
        f.contract_type_main,
        f.base_salary_predict,
        f.base_salary_fact,
        p.gross_pay,
        p.bonuses_gross_pay,
        p.net_pay,
        case when p.gross_pay = 0 then 0 else round(1 - p.net_pay / p.gross_pay, 4) end as tax_rate,
        coalesce(
            avg(p.bonuses_gross_pay) over (partition by f.contract_oid order by f.active_month range between unbounded preceding and current row), 0
        ) as avg_bonus
    from final_by_month as f
        left join payments as p
            on f.contract_oid = p.contract_oid and f.active_month = p.month
        left join country_tax_rate as t
            on f.country = t.country
),


all_predicts as (
    select
        *,
        coalesce(lag(avg_bonus) over (partition by contract_oid order by active_month), 0) as lag_bonus,
        case
            when coalesce(lag(tax_rate) over (partition by contract_oid order by active_month), 0) = 0 then country_tax_rate else
                coalesce(lag(tax_rate) over (partition by contract_oid order by active_month), 0)
        end as lag_fact_tax_rate,
        base_salary_predict + lag_bonus as gross_pay_predict,
        case
            when date_trunc('month', start_date) = active_month or country = 'AE' then gross_pay_predict * (1 - country_tax_rate)
            else gross_pay_predict * (1 - lag_fact_tax_rate)
        end as net_pay_predict
    from final_by_month_cleaned
)

select
    {{ dbt_utils.generate_surrogate_key(['ap.contract_oid', 'ap.active_month']) }} as unique_key,
    c.payroll_legal_entity_id as legal_entity_id,
    c.organization_id,
    ap.active_month,
    ap.contract_id,
    ap.contract_oid,
    ap.start_date,
    ap.end_date,
    ap.country,
    ap.salary_currency,
    ap.admin_dash_link,
    ap.contract_type_main,
    ap.base_salary_predict,
    ap.base_salary_fact,
    ap.gross_pay_predict,
    ap.gross_pay as gross_pay_fact,
    ap.net_pay_predict,
    ap.net_pay as net_pay_fact
from all_predicts as ap
    left join {{ ref('int_contracts') }} as c
        on ap.contract_id = c.contract_id
