-- fx_forecast_eor_gp_payroll

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
  )
}}

with eor_gp_base_forecast as (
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
),

load_fx as (
    select
        conversion_date,
        to_currency,
        fx_rate

    from {{ ref('int_forex') }}
    where conversion_date >= '2024-01-01'
),

eor_gp_base_forecast_with_usd as (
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

    from eor_gp_base_forecast as f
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
    where type in ('PAYMENT', 'GP_FUNDING_STATEMENT')
),

payment_statements as (
    select
        invoice_id,
        payment_currency,
        due_date

    from {{ ref('int_payment_statements') }}
),

payment_request as (
    select
        method_client_ref,
        payroll_event_id
    from {{ ref('int_payment_requests') }}
    where status = 'COMPLETED'
),

gp_salary_payin_with_closest_child_invoice as (
    select
        -- Forecast
        f.active_month,
        f.salary_expected_pay_date,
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

    from eor_gp_base_forecast_with_usd as f
        left join payment_request as pr on f.contract_oid = pr.method_client_ref
        left join {{ ref('stg_deel_public__payroll_funding') }} as pf on pr.payroll_event_id = pf.payroll_event_external_id
        left join child_invoice as i on pf.funding_invoice_id = i.invoice_id and i.type = 'GP_FUNDING_STATEMENT'
    where f.contract_type_main = 'gp'
    -- Getting the closest child invoice for a given contract (comparing expected payment and invoice due date). Help to get the parent invoice currency afterwards.
    qualify rn_closest_invoice = 1
),

gp_salary_payin_with_invoices as (
    select
        pa.*,
        coalesce(pay_stat.payment_currency, pa.salary_currency) as payin_currency -- We use the parent invoice payment currency, if we don't have it we use the currency from the contract.

    from gp_salary_payin_with_closest_child_invoice as pa
        left join payment_statements as pay_stat on pa.parent_invoice_id = pay_stat.invoice_id
),

eor_salary_payin_with_closest_child_invoice as (
    select
        -- Forecast
        f.active_month,
        f.salary_expected_pay_date,
        f.contract_id,
        f.salary_currency,
        f.gross_pay_predict_lc,
        f.gross_pay_predict_usd,
        f.gross_pay_fact_lc,
        f.gross_pay_fact_usd,
        f.net_pay_fact_lc,
        f.net_pay_fact_usd,
        f.net_pay_predict_lc,
        f.net_pay_predict_usd,
        abs(datediff('day', f.salary_expected_pay_date, i.invoice_due_date)) as diff_expected_and_due,
        row_number() over (partition by f.contract_id, f.salary_expected_pay_date order by diff_expected_and_due asc) as rn_closest_invoice,

        -- Child Invoice
        i.invoice_id,
        i.parent_invoice_id,
        i.invoice_amount_usd,
        i.invoice_created_at,
        i.invoice_due_date,
        i.invoice_payment_currency

    from eor_gp_base_forecast_with_usd as f
        left join child_invoice as i on f.contract_id = i.contract_id and i.type = 'PAYMENT'
    where f.contract_type_main = 'eor'
    -- Getting the closest child invoice for a given contract (comparing expected payment and invoice due date). Help to get the parent invoice currency afterwards.
    qualify rn_closest_invoice = 1
),

eor_salary_payin_with_invoices as (
    select
        pa.*,
        pay_stat.due_date as parent_due_date,
        coalesce(pay_stat.payment_currency, pa.salary_currency) as payin_currency -- We use the parent invoice payment currency, if we don't have it we use the currency from the contract.

    from eor_salary_payin_with_closest_child_invoice as pa
        left join payment_statements as pay_stat on pa.parent_invoice_id = pay_stat.invoice_id
),

eor_payout_to_payin_density_function as (
    select distinct
        datediff('day', salary_expected_pay_date, parent_due_date) as date_diff_payout_to_payin,
        payin_currency,
        count(*) over (partition by payin_currency, date_diff_payout_to_payin) as count_bucket,
        count(*) over (partition by payin_currency) as count_total,
        count_bucket / count_total as percentage_bucket

    from eor_salary_payin_with_invoices
    where date_diff_payout_to_payin between -7 and -1
),

gp_payout_to_payin_density_function as (
    select distinct
        datediff('day', salary_expected_pay_date, invoice_due_date) as date_diff_payout_to_payin,
        payin_currency,
        count(*) over (partition by payin_currency, date_diff_payout_to_payin) as count_bucket,
        count(*) over (partition by payin_currency) as count_total,
        count_bucket / count_total as percentage_bucket

    from gp_salary_payin_with_invoices
    where date_diff_payout_to_payin between -7 and -1
),

eor_salary_payin as (
    select
        'eor_salary_payin' as forecast_type,
        'INCOMING' as direction,
        s.payin_currency as currency,
        dateadd('day', d.date_diff_payout_to_payin, s.salary_expected_pay_date) as forecast_date,
        sum(s.gross_pay_predict_lc * d.percentage_bucket) as forecast_amount_lc,
        sum(s.gross_pay_predict_usd * d.percentage_bucket) as forecast_amount_usd,
        0 as fact_amount_lc,
        0 as fact_amount_usd

    from eor_salary_payin_with_invoices as s
        left join eor_payout_to_payin_density_function as d on s.payin_currency = d.payin_currency
    group by all
),

gp_salary_payin as (
    select
        'gp_salary_payin' as forecast_type,
        'INCOMING' as direction,
        s.payin_currency as currency,
        dateadd('day', d.date_diff_payout_to_payin, s.salary_expected_pay_date) as forecast_date,
        sum(s.gross_pay_predict_lc * d.percentage_bucket) as forecast_amount_lc,
        sum(s.gross_pay_predict_usd * d.percentage_bucket) as forecast_amount_usd,
        0 as fact_amount_lc,
        0 as fact_amount_usd

    from gp_salary_payin_with_invoices as s
        left join gp_payout_to_payin_density_function as d on s.payin_currency = d.payin_currency
    group by all
),

eor_salary_payout as (
    select
        'eor_salary_payout' as forecast_type,
        'OUTGOING' as direction,
        salary_currency as currency,
        salary_expected_pay_date as forecast_date,
        sum(net_pay_predict_lc) as forecast_amount_lc,
        sum(net_pay_predict_usd) as forecast_amount_usd,
        sum(net_pay_fact_lc) as fact_amount_lc,
        sum(net_pay_fact_usd) as fact_amount_usd

    from eor_gp_base_forecast_with_usd
    where contract_type_main = 'eor'
    group by all
),

gp_salary_payout as (
    select
        'gp_salary_payout' as forecast_type,
        'OUTGOING' as direction,
        salary_currency as currency,
        salary_expected_pay_date as forecast_date,
        sum(net_pay_predict_lc) as forecast_amount_lc,
        sum(net_pay_predict_usd) as forecast_amount_usd,
        sum(net_pay_fact_lc) as fact_amount_lc,
        sum(net_pay_fact_usd) as fact_amount_usd

    from eor_gp_base_forecast_with_usd
    where contract_type_main = 'gp'
    group by all
),

unioned as (
    select *
    from gp_salary_payin
    union all
    select *
    from eor_salary_payin
    union all
    select *
    from eor_salary_payout
    union all
    select *
    from gp_salary_payout
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['forecast_type', 'direction', 'currency', 'forecast_date']) }} as unique_key,
        *

    from unioned
)

select * from final
