-- rpt_payroll_forecast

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
        iff(c.contract_type_main = 'gp', coalesce(ee.starter_cycle_start_date, c.activated_at::date), c.activated_at::date) as start_date,
        c.deactivated_at::date as end_date,
        c.status,
        c.contract_country as country,
        c.admin_dash_link,
        et.annualized_compensation_estimated as salary,
        et.compensation_currency as salary_currency,
        c.contract_type_main,
        case when c.contract_type_main in ('eor', 'peo') then 'DEEL' else gpe.payment_method end as payment_method,
        ee.payroll_settings_id
    from {{ ref('int_contracts') }} as c
        left join {{ ref('int_employment_terms') }} as et
            on c.contract_id = et.contract_id
        left join {{ ref('dim_gp_entities') }} as gpe
            on c.client_legal_entity_id = gpe.payroll_legal_entity_id
        left join {{ ref('int_deel_employment_enriched') }} as ee
            on c.contract_oid = ee.contract_oid
        left join {{ ref('int_peo_contracts') }} as peo
            on c.contract_oid = peo.contract_oid
    where
        c.contract_type_main in ('peo', 'eor', 'gp')
        and c.is_hourly_compensation = false
        and c.activated_at is not null
        and ((c.start_date <= c.end_date) or c.end_date is null)
        and et.is_active_employment_term = true
        -- we assume clients that show as null in peo clients are not processed by us
        and iff(c.contract_type_main = 'peo', coalesce(peo.is_client_new_instance, false), true) = true
),

dim_date as (
    select date
    from {{ ref('dim_date') }}
    where date >= '2023-01-01' and date < date_trunc('month', current_date()) + 180
),

days_in_month as (
    select
        date_trunc('month', date) as month,
        count(distinct date) as days_in_month
    from {{ ref('dim_date') }}
    group by 1
),

payroll_calendars as (
    select
        payroll_settings_id,
        cycle_start_date,
        case
            when
                (lead(cycle_start_date) over (partition by payroll_settings_id order by cycle_start_date) - 1) is null
                then last_day(cycle_start_date)
            else (lead(cycle_start_date) over (partition by payroll_settings_id order by cycle_start_date) - 1)
        end as cycle_end_date,
        pay_date
    from {{ ref('stg_deel_employment__payroll_calendar') }}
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
    where contract_type_main in ('eor', 'gp', 'peo')
    qualify employment_term_effective_date_end != employment_term_effective_date
),

last_payment_currency as (
    select
        beneficiary_id as contract_oid,
        last_execution_date as execution_date,
        currency
    from {{ ref('fact_payment_requests') }}
    where status = 'SUCCEEDED'
    qualify row_number() over (partition by contract_oid order by execution_date desc) = 1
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
        c.payroll_settings_id,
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
        cj.payroll_settings_id,
        scl.employment_term_effective_date,
        scl.employment_term_effective_date_end,
        scl.cl_annual_salary
    from contracts_joined as cj
        left join salary_change_log as scl
            on cj.contract_oid = scl.contract_oid
    where
        cj.active_date >= scl.employment_term_effective_date
        and cj.active_date < scl.employment_term_effective_date_end
        and cj.is_active_day = 1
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
        cj.payroll_settings_id,
        m.days_in_month as days_in_month,
        sum(cj.is_active_day) over (partition by cj.contract_oid, cj.active_month) as cnt_active_days
    from contracts_salary_change_joined as cj
        left join days_in_month as m
            on cj.active_month = m.month

),

payroll_processing as (
    select
        pp.contract_oid,
        pp.contract_id,
        pc.expected_pay_date,
        pp.cycle_start_date,
        pp.cycle_end_date,
        pc.cycle_state,
        pp.payroll_legal_entity_country_code as country_code,
        pp.payroll_event_id,
        case
            when pp.g2n_currency_code = 'GHC' then 'GHS'
            when pp.g2n_currency_code = 'ZMK' then 'ZMW'
            when pp.g2n_currency_code = 'LTL' then 'EUR'
            when pp.g2n_currency_code = 'MTL' then 'EUR'
            when pp.g2n_currency_code = 'AZM' then 'AZN'
            when pp.g2n_currency_code = 'EEK' then 'EUR'
            when pp.g2n_currency_code = 'TRL' then 'TRY'
            when pp.g2n_currency_code = 'MZM' then 'MZN'
            when pp.g2n_currency_code = 'LVL' then 'EUR'
            when pp.g2n_currency_code = 'CYP' then 'EUR'
            when pp.g2n_currency_code = 'SIT' then 'EUR'
            when pp.g2n_currency_code = 'TRL' then 'EUR'
            when pp.g2n_currency_code = 'ROL' then 'RON'
            when pp.g2n_currency_code = 'MGF' then 'MGA'
            when pp.g2n_currency_code = 'SKK' then 'EUR'
            when pp.g2n_currency_code = 'BYR' then 'BYN'
            else pp.g2n_currency_code
        end as g2n_currency_code_adj,
        coalesce(pp.payout_request_currency_code, lp.currency, pp.g2n_currency_code) as payment_currency_adj,
        pp.payroll_legal_entity_country_code as country,
        case when pp.base_salary = 0 then pp.gross_pay else pp.base_salary end as base_salary,
        case when pp.gross_pay = 0 then pp.base_salary else pp.gross_pay end as gross_pay,
        case when gross_pay = 0 then 0 else pp.gross_pay end - pp.base_salary as bonuses_gross_pay,
        pp.net_pay as net_pay
    from {{ ref('int_payroll_processing') }} as pp
        left join {{ ref('fact_payroll_cycles') }} as pc
            on pp.payroll_event_id = pc.payroll_event_id
        left join last_payment_currency as lp
            on pp.contract_oid = lp.contract_oid
    where
        pp.contract_type_main in ('gp', 'eor', 'peo')
        and pp.payroll_event_type = 'REGULAR'
),

payroll_processing_adj as (
    select
        pp.*,
        f1.fx_rate as g2n_currency_to_usd_fx_rate,
        f2.fx_rate as payout_request_currency_to_usd_fx_rate,
        pp.base_salary / g2n_currency_to_usd_fx_rate * payout_request_currency_to_usd_fx_rate as base_salary_payout_currency,
        pp.gross_pay / g2n_currency_to_usd_fx_rate * payout_request_currency_to_usd_fx_rate as gross_pay_payout_currency,
        pp.bonuses_gross_pay / g2n_currency_to_usd_fx_rate * payout_request_currency_to_usd_fx_rate as bonuses_gross_pay_payout_currency,
        pp.net_pay / g2n_currency_to_usd_fx_rate * payout_request_currency_to_usd_fx_rate as net_pay_payout_currency
    from payroll_processing as pp
        left join {{ ref('int_forex') }} as f1
            on
                pp.g2n_currency_code_adj = f1.to_currency
                and date_trunc('day', f1.conversion_date) = date_trunc('day', pp.cycle_start_date)
        left join {{ ref('int_forex') }} as f2
            on
                pp.payment_currency_adj = f2.to_currency
                and date_trunc('day', f2.conversion_date) = date_trunc('day', pp.cycle_start_date)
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
        median(gross_pay_payout_currency - base_salary_payout_currency) as median_bonus
    from payroll_processing_adj
    where gross_pay_payout_currency > 0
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
        coalesce(lpc.currency, f.salary_currency) as salary_currency,
        f.cl_annual_salary,
        f.contract_type_main,
        f.is_active_day,
        f.days_in_month,
        f.cnt_active_days,
        f.payroll_settings_id,
        last_day(f.active_month) as last_day_of_active_month,
        case
            when dayofweek(last_day_of_active_month) = 6 then dateadd(day, -1, last_day_of_active_month)
            when dayofweek(last_day_of_active_month) = 0 then dateadd(day, -2, last_day_of_active_month)
            else last_day_of_active_month
        end as last_business_day_of_active_month,
        coalesce(pp.expected_pay_date, cal.pay_date, cal.cycle_end_date, last_business_day_of_active_month) as expected_pay_date,
        pp.cycle_start_date,
        pp.cycle_end_date,
        pp.payroll_event_id,
        f.cl_annual_salary / 12 / f.days_in_month as base_salary_predict,
        pp.base_salary_payout_currency / datediff('d', pp.cycle_start_date, pp.cycle_end_date) as base_salary_fact,
        case when pp.cycle_state = 'CLOSED' or pp.cycle_state is null then base_salary_fact else coalesce(base_salary_fact, base_salary_predict) end
            as base_salary_predict_with_g2n,
        base_salary_predict + (coalesce(bonuses_per_contract.median_bonus, 0) / f.days_in_month) as gross_pay_predict,
        pp.gross_pay_payout_currency / datediff('d', pp.cycle_start_date, pp.cycle_end_date) as gross_pay_fact,
        case when pp.cycle_state = 'CLOSED' or pp.cycle_state is null then gross_pay_fact else coalesce(gross_pay_fact, gross_pay_predict) end
            as gross_pay_predict_with_g2n,
        gross_pay_predict * (1 - coalesce(contract_tax_rate.median_tax_rate_per_contract, country_tax_rate.median_tax_rate)) as net_pay_predict,
        pp.net_pay_payout_currency / datediff('d', pp.cycle_start_date, pp.cycle_end_date) as net_pay_fact,
        case when pp.cycle_state = 'CLOSED' or pp.cycle_state is null then net_pay_fact else coalesce(net_pay_fact, net_pay_predict) end
            as net_pay_predict_with_g2n,
        gross_pay_predict - net_pay_predict as liabilities_predict,
        gross_pay_fact - net_pay_fact as liabilities_fact,
        gross_pay_predict_with_g2n - net_pay_predict_with_g2n as liabilities_predict_with_g2n
    from contracts_final as f
        left join payroll_processing_adj as pp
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
        left join last_payment_currency as lpc
            on f.contract_oid = lpc.contract_oid
        left join payroll_calendars as cal
            on
                f.payroll_settings_id = cal.payroll_settings_id
                and f.active_date >= cal.cycle_start_date
                and f.active_date <= cal.cycle_end_date
),

forex as (
    select
        date_trunc('month', conversion_date) as conversion_month,
        from_currency,
        to_currency,
        median(fx_rate) as median_fx_rate
    from {{ ref('int_forex') }}
    group by all
),

forex_last_fx_rate as (
    select
        from_currency,
        to_currency,
        fx_rate as last_fx_rate
    from {{ ref('int_forex') }}
    qualify row_number() over (partition by to_currency order by conversion_date desc) = 1
)

select
    {{ dbt_utils.generate_surrogate_key(['fp.contract_oid', 'fp.expected_pay_date', 'fp.active_month']) }} as unique_key,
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
    iff(date_trunc('month', fp.start_date) = fp.active_month, true, false) as is_new_contract,
    coalesce(f.median_fx_rate, flr.last_fx_rate) as fx_rate,
    sum(fp.base_salary_predict) as base_salary_predict,
    sum(fp.base_salary_predict) / fx_rate as base_salary_predict_usd,
    sum(fp.base_salary_fact) as base_salary_fact,
    sum(fp.base_salary_fact) / fx_rate as base_salary_fact_usd,
    sum(fp.base_salary_predict_with_g2n) as base_salary_predict_with_g2n,
    sum(fp.base_salary_predict_with_g2n) / fx_rate as base_salary_predict_with_g2n_usd,
    sum(fp.gross_pay_predict) as gross_pay_predict,
    sum(fp.gross_pay_predict) / fx_rate as gross_pay_predict_usd,
    sum(fp.gross_pay_fact) as gross_pay_fact,
    sum(fp.gross_pay_fact) / fx_rate as gross_pay_fact_usd,
    sum(fp.gross_pay_predict_with_g2n) as gross_pay_predict_with_g2n,
    sum(fp.gross_pay_predict_with_g2n) / fx_rate as gross_pay_predict_with_g2n_usd,
    sum(fp.net_pay_predict) as net_pay_predict,
    sum(fp.net_pay_predict) / fx_rate as net_pay_predict_usd,
    sum(fp.net_pay_fact) as net_pay_fact,
    sum(fp.net_pay_fact) / fx_rate as net_pay_fact_usd,
    sum(fp.net_pay_predict_with_g2n) as net_pay_predict_with_g2n,
    sum(fp.net_pay_predict_with_g2n) / fx_rate as net_pay_predict_with_g2n_usd,
    sum(fp.liabilities_predict) as liabilities_predict,
    sum(fp.liabilities_predict) / fx_rate as liabilities_predict_usd,
    sum(fp.liabilities_fact) as liabilities_fact,
    sum(fp.liabilities_fact) / fx_rate as liabilities_fact_usd,
    sum(fp.liabilities_predict_with_g2n) as liabilities_predict_with_g2n,
    sum(fp.liabilities_predict_with_g2n) / fx_rate as liabilities_predict_with_g2n_usd
from final_predict as fp
    left join {{ ref('int_contracts') }} as c
        on fp.contract_id = c.contract_id
    left join forex as f
        on
            fp.active_month = f.conversion_month
            and fp.salary_currency = f.to_currency
    left join forex_last_fx_rate as flr
        on fp.salary_currency = flr.to_currency
group by all
order by 1, 2, 3
