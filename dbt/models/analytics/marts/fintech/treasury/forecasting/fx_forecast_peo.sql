-- fx_forecast_peo

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
  )
}}

with date_spine as (
    select date
    from {{ ref('dim_date') }}
    where date between '2023-01-01' and dateadd('month', 6, current_date)
),

currency_spine as (
    select distinct currency_code
    from {{ ref('countries') }}
),

spine as (
    select
        c.*,
        d.*

    from date_spine as d
        left join currency_spine as c
),

peo_base_forecast as (
    select
        unique_key,
        legal_entity_id,
        organization_id,
        salary_expected_pay_date,
        active_month,
        liability_expected_pay_date,
        contract_id,
        contract_oid,
        start_date,
        end_date,
        country,
        salary_currency,
        admin_dash_link,
        contract_type_main,
        fx_rate,
        base_salary_predict,
        base_salary_fact,
        base_salary_predict_with_g2n,
        gross_pay_predict,
        gross_pay_fact,
        gross_pay_predict_with_g2n,
        net_pay_predict,
        net_pay_fact,
        net_pay_predict_with_g2n,
        liabilities_predict,
        liabilities_fact,
        liabilities_predict_with_g2n
    from {{ ref('rpt_payroll_forecast') }}
    where contract_type_main in ('peo')
),

load_fx as (
    select
        conversion_date,
        to_currency,
        fx_rate

    from {{ ref('int_forex') }}
    where conversion_date >= '2023-01-01'
),

peo_base_forecast_with_usd as (
    select
        f.*,
        f.gross_pay_predict as gross_pay_predict_lc,
        f.gross_pay_fact as gross_pay_fact_lc,
        f.net_pay_predict as net_pay_predict_lc,
        f.net_pay_fact as net_pay_fact_lc,
        f.gross_pay_predict / coalesce(fx_salary_date.fx_rate, fx_today_date.fx_rate) as gross_pay_predict_usd,
        f.gross_pay_fact / coalesce(fx_salary_date.fx_rate, fx_today_date.fx_rate) as gross_pay_fact_usd,
        f.net_pay_predict / coalesce(fx_salary_date.fx_rate, fx_today_date.fx_rate) as net_pay_predict_usd,
        f.net_pay_fact / coalesce(fx_salary_date.fx_rate, fx_today_date.fx_rate) as net_pay_fact_usd

    from peo_base_forecast as f
        left join
            load_fx as fx_salary_date
            on f.salary_currency = fx_salary_date.to_currency and f.salary_expected_pay_date = fx_salary_date.conversion_date
        left join load_fx as fx_today_date on f.salary_currency = fx_today_date.to_currency and current_date = fx_today_date.conversion_date
),

child_invoice as (
    select
        invoice_id,
        parent_invoice_id,
        contract_id,
        type,
        amount_usd as invoice_amount_usd,
        created_at as invoice_created_at,
        due_date as invoice_due_date,
        payment_currency as invoice_payment_currency

    from {{ ref('int_child_invoices') }}
    where type in ('PAYMENT', 'PEO_FUNDING_STATEMENT')
),

payment_statements as (
    select
        invoice_id,
        payment_currency,
        transaction_created_at

    from {{ ref('int_fintech_parent_invoices') }}
),

payment_request as (
    select distinct
        beneficiary_id,
        payroll_event_id
    from {{ ref('int_payment_requests') }}
    where status not in ('PARTIALLY_FAILED', 'REQUEST_FAILED', 'FAILED', 'CANCELLED')
),

peo_salary_payin_with_closest_child_invoice as (
    select
        -- Forecast
        f.active_month,
        f.salary_expected_pay_date,
        f.liability_expected_pay_date,
        f.contract_id,
        f.salary_currency,
        f.gross_pay_predict_lc,
        f.gross_pay_predict_usd,
        f.gross_pay_fact_lc,
        f.gross_pay_fact_usd,
        f.net_pay_predict_lc,
        f.net_pay_predict_usd,
        f.net_pay_fact_lc,
        f.net_pay_fact_usd,
        abs(datediff('day', f.salary_expected_pay_date, i.invoice_due_date)) as diff_expected_and_due,
        row_number() over (partition by f.contract_id, f.salary_expected_pay_date order by diff_expected_and_due asc) as rn_closest_invoice,

        -- Child Invoice
        i.invoice_id,
        i.parent_invoice_id,
        i.invoice_amount_usd,
        i.invoice_created_at,
        i.invoice_due_date,
        i.invoice_payment_currency

    from peo_base_forecast_with_usd as f
        left join payment_request as pr on f.contract_oid = pr.beneficiary_id
        left join {{ ref('stg_deel_public__payroll_funding') }} as pf on pr.payroll_event_id = pf.payroll_event_external_id
        left join child_invoice as i on pf.funding_invoice_id = i.invoice_id and i.type in ('PEO_FUNDING_STATEMENT')
    -- Getting the closest child invoice for a given contract (comparing expected payment and invoice due date). Help to get the parent invoice currency afterwards.
    qualify rn_closest_invoice = 1
),

-- Forecast computation
peo_salary_payin_with_invoices as (
    select
        pa.*,
        pay_stat.transaction_created_at as parent_financial_transaction_created_at,
        coalesce(pay_stat.payment_currency, pa.salary_currency) as payin_currency -- We use the parent invoice payment currency, if we don't have it we use the currency from the contract.

    from peo_salary_payin_with_closest_child_invoice as pa
        left join payment_statements as pay_stat on pa.parent_invoice_id = pay_stat.invoice_id
),

peo_payout_to_payin_salary_density_function as (
    select distinct
        coalesce(datediff('day', salary_expected_pay_date, parent_financial_transaction_created_at::date), null) as date_diff_payout_to_payin, -- Average days between both dates when due date is filled
        payin_currency,
        sum(net_pay_predict_usd) over (partition by payin_currency, date_diff_payout_to_payin) as sum_bucket,
        sum(net_pay_predict_usd) over (partition by payin_currency) as sum_total,
        sum_bucket / sum_total as percentage_bucket

    from peo_salary_payin_with_invoices
    where
        date_diff_payout_to_payin between -15 and 10
        and salary_expected_pay_date between dateadd('month', -3, current_date) and date_trunc('month', current_date)
),

peo_payout_to_payin_liability_density_function as (
    select distinct
        coalesce(datediff('day', liability_expected_pay_date, parent_financial_transaction_created_at::date), null) as date_diff_payout_to_payin, -- Average days between both dates when due date is filled
        payin_currency,
        sum(gross_pay_predict_usd - net_pay_predict_usd) over (partition by payin_currency, date_diff_payout_to_payin) as sum_bucket,
        sum(gross_pay_predict_usd - net_pay_predict_usd) over (partition by payin_currency) as sum_total,
        sum_bucket / sum_total as percentage_bucket

    from peo_salary_payin_with_invoices
    where
        date_diff_payout_to_payin between -15 and 10
        and liability_expected_pay_date between dateadd('month', -3, current_date) and date_trunc('month', current_date)
),

peo_salary_payin_forecast as (
    select
        s.payin_currency as currency,
        dateadd('day', d.date_diff_payout_to_payin, s.salary_expected_pay_date) as forecast_date,
        sum(s.net_pay_predict_lc * d.percentage_bucket) as forecast_amount_lc,
        sum(s.net_pay_predict_usd * d.percentage_bucket) as forecast_amount_usd

    from peo_salary_payin_with_invoices as s
        left join peo_payout_to_payin_salary_density_function as d on s.payin_currency = d.payin_currency
    group by all
),

peo_liability_payin_forecast as (
    select
        s.payin_currency as currency,
        dateadd('day', d.date_diff_payout_to_payin, s.liability_expected_pay_date) as forecast_date,
        sum((s.gross_pay_predict_lc - s.net_pay_predict_lc) * d.percentage_bucket) as forecast_amount_lc,
        sum((s.gross_pay_predict_usd - s.net_pay_predict_usd) * d.percentage_bucket) as forecast_amount_usd

    from peo_salary_payin_with_invoices as s
        left join peo_payout_to_payin_liability_density_function as d on s.payin_currency = d.payin_currency
    group by all
),

peo_salary_payout_forecast as (
    select
        salary_currency as currency,
        salary_expected_pay_date as forecast_date,
        sum(net_pay_predict_lc) as forecast_amount_lc,
        sum(net_pay_predict_usd) as forecast_amount_usd

    from peo_base_forecast_with_usd
    group by all
),

peo_liability_payout_forecast as (
    select
        salary_currency as currency,
        liability_expected_pay_date as forecast_date,
        sum(gross_pay_predict_lc - net_pay_predict_lc) as forecast_amount_lc,
        sum(gross_pay_predict_usd - net_pay_predict_usd) as forecast_amount_usd

    from peo_base_forecast_with_usd
    group by all
),

-- Actual computation
peo_salary_payout_actual as (
    select
        date_trunc('day', c.expected_pay_date) as actual_date,
        p.currency,
        sum(p.payout_package_amount) as total_actual_lc,
        sum(p.payout_package_amount_usd) as total_actual_usd

    from {{ ref('fintech_payout_payslip') }} as p
        left join {{ ref('fact_payroll_cycles') }} as c
            on
                p.payroll_event_id = c.payroll_event_id
    where
        p.product in ('PEO')
        and p.status = 'SUCCEEDED'
        and c.expected_pay_date < current_date
    group by all
),

peo_salary_payin_actual as (
    select
        date_trunc('day', p.transaction_created_at::date) as actual_date,
        c.payment_currency as currency,
        sum(c.employee_funding_lc) as total_actual_lc,
        sum(c.employee_funding_usd) as total_actual_usd

    from {{ ref('int_fintech_child_invoices') }} as c
        left join payment_statements as p on c.parent_invoice_id = p.invoice_id
    where c.type in ('PEO_FUNDING_STATEMENT')
    group by all
),

peo_liability_payin_actual as (
    select
        date_trunc('day', p.transaction_created_at::date) as actual_date,
        c.payment_currency as currency,
        0 as total_actual_lc,
        0 as total_actual_usd

    from {{ ref('int_fintech_child_invoices') }} as c
        left join payment_statements as p on c.parent_invoice_id = p.invoice_id
    where c.type in ('PEO_FUNDING_STATEMENT')
    group by all
),

peo_liability_payout_actual as (
    select
        date_trunc('day', t.created_at) as actual_date,
        t.currency,
        sum(t.amount) as total_actual_lc,
        sum(t.usd_amount) as total_actual_usd

    from {{ ref('fact_treasury_transactions') }} as t
    left join {{ ref('fact_treasury_reconciliations') }} as r on t.reconciliation_id=r.reconciliation_id
    where t.financial_account_id = 3767
        and r.deel_platform_type is null
        and t.direction = 'OUTGOING'
    group by all
),

-- Join spine with forecast and actual
peo_salary_payin as (
    select
        'peo_salary_payin' as forecast_type,
        'INCOMING' as direction,
        s.currency_code as currency,
        s.date as forecast_date,
        sum(coalesce(f.forecast_amount_lc, 0)) as forecast_amount_lc,
        sum(coalesce(f.forecast_amount_usd, 0)) as forecast_amount_usd,
        sum(coalesce(a.total_actual_lc, 0)) as fact_amount_lc,
        sum(coalesce(a.total_actual_usd, 0)) as fact_amount_usd

    from spine as s
        left join peo_salary_payin_forecast as f on s.date = f.forecast_date and s.currency_code = f.currency
        left join peo_salary_payin_actual as a on s.date = a.actual_date and s.currency_code = a.currency
    group by all
),

peo_salary_payout as (
    select
        'peo_salary_payout' as forecast_type,
        'OUTGOING' as direction,
        s.currency_code as currency,
        s.date as forecast_date,
        sum(coalesce(f.forecast_amount_lc, 0)) as forecast_amount_lc,
        sum(coalesce(f.forecast_amount_usd, 0)) as forecast_amount_usd,
        sum(coalesce(a.total_actual_lc, 0)) as fact_amount_lc,
        sum(coalesce(a.total_actual_usd, 0)) as fact_amount_usd

    from spine as s
        left join peo_salary_payout_forecast as f on s.date = f.forecast_date and s.currency_code = f.currency
        left join peo_salary_payout_actual as a on s.date = a.actual_date and s.currency_code = a.currency
    group by all
),

peo_liability_payout as (
    select
        'peo_liability_payout' as forecast_type,
        'OUTGOING' as direction,
        s.currency_code as currency,
        s.date as forecast_date,
        sum(coalesce(f.forecast_amount_lc, 0)) as forecast_amount_lc,
        sum(coalesce(f.forecast_amount_usd, 0)) as forecast_amount_usd,
        sum(coalesce(a.total_actual_lc, 0)) as fact_amount_lc,
        sum(coalesce(a.total_actual_usd, 0)) as fact_amount_usd

    from spine as s
        left join peo_liability_payout_forecast as f on s.date = f.forecast_date and s.currency_code = f.currency
        left join peo_liability_payout_actual as a on s.date = a.actual_date and s.currency_code = a.currency
    group by all
),

peo_liability_payin as (
    select
        'peo_liability_payin' as forecast_type,
        'INCOMING' as direction,
        s.currency_code as currency,
        s.date as forecast_date,
        sum(coalesce(f.forecast_amount_lc, 0)) as forecast_amount_lc,
        sum(coalesce(f.forecast_amount_usd, 0)) as forecast_amount_usd,
        sum(coalesce(a.total_actual_lc, 0)) as fact_amount_lc,
        sum(coalesce(a.total_actual_usd, 0)) as fact_amount_usd

    from spine as s
        left join peo_liability_payin_forecast as f on s.date = f.forecast_date and s.currency_code = f.currency
        left join peo_liability_payin_actual as a on s.date = a.actual_date and s.currency_code = a.currency
    group by all
),

unioned as (
    select *
    from peo_salary_payin
    union all
    select *
    from peo_salary_payout
    union all
    select *
    from peo_liability_payout
    union all
    select *
    from peo_liability_payin
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['forecast_type', 'direction', 'currency', 'forecast_date']) }} as unique_key,
        *

    from unioned
)

select * from final
