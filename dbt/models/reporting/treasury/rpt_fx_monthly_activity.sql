-- rpt_fx_monthly_activity

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['bi_daily']
) }}

with base_invoices as (
    {{ dbt_utils.union_relations([
        ref('int_child_invoices'),
        ref('int_credit_notes'),
        ref('int_payment_statements'),
        ref('int_refund_statements')
    ]) }}
),

distinct_currencies as ( -- all distinct currencies
    select distinct currency
    from base_invoices
),

int_finance_contracts as (
    select *
    from {{ ref('int_finance_contracts') }}
),

distinct_contracts as ( -- all types of contract_aggregation
    select distinct
        case
            when contract_aggregation in ('cor', 'cor_fee') then 'ic'
            when contract_aggregation in ('ic', 'eor', 'gp') then contract_aggregation
            else 'others'
        end as contract_aggregation
    from int_finance_contracts
),

all_dates_currency_contracts as ( -- main table with all months, contracts and currencies
    select distinct
        date_trunc(month, dd.date) as date,
        cr.currency,
        co.contract_aggregation
    from {{ ref('dim_date') }} as dd
        cross join distinct_currencies as cr
        cross join distinct_contracts as co
    where
        dd.date >= '2023-01-01'
),

base_invoices_currency as ( -- Invoice currency amount
    select
        date_trunc(month, i.paid_at) as paid_date,
        i.currency as currency,
        coalesce(fc.contract_aggregation, 'others') as contract_aggregation,
        round(sum(i.amount), 1) as sum_amount_,
        round(sum(i.amount_usd), 1) as sum_amount_usd_
    from base_invoices as i
        left join int_finance_contracts as fc
            on i.contract_id = fc.contract_id
    where
        i.is_paid
        and i.is_parent_invoice = false
        and i.type not in ('CREDIT_NOTE', 'EOR_DEPOSIT', 'GP_DEPOSIT_STATEMENT', 'SHIELD_DEPOSIT')
    group by all
),

base_invoices_payment_currency as ( -- Invoice payment currency amount
    select
        date_trunc(month, i.paid_at) as paid_date,
        i.payment_currency as currency,
        coalesce(fc.contract_aggregation, 'others') as contract_aggregation,
        round(sum(i.payment_amount), 1) as sum_of_payment_amount_,
        round(sum(i.payment_amount_usd), 1) as sum_of_payment_amount_usd_

    from base_invoices as i
        left join int_finance_contracts as fc
            on i.contract_id = fc.contract_id
    where
        i.is_paid
        and i.is_parent_invoice = false
        and i.type not in ('CREDIT_NOTE', 'EOR_DEPOSIT', 'GP_DEPOSIT_STATEMENT', 'SHIELD_DEPOSIT')
    group by all
),

base_withdrawal_cashout as ( -- Final cashout from contractors
    select
        date_trunc(month, payment_created_at) as paid_date,
        cashout_currency as currency,
        'ic' as contract_aggregation,
        round(sum(total_cashout_lc), 1) as sum_of_total_cashout_lc_,
        round(sum(total_cashout_usd), 1) as sum_of_total_cashout_usd_

    from {{ ref('contractor_withdrawals_fintech_margin') }}
    group by all
),

base_initial_withdrawal as ( -- Initial cashout from contractors
    select
        date_trunc(month, payment_created_at) as paid_date,
        initial_withdrawal_currency as currency,
        'ic' as contract_aggregation,
        round(sum(initial_withdrawal_amount), 1) as sum_of_initial_withdrawal_amount_,
        round(sum(initial_withdrawal_amount_usd), 1) as sum_of_initial_withdrawal_amount_usd_

    from {{ ref('contractor_withdrawals_fintech_margin') }}
    group by all
),

base_source as ( -- FX transactions aggregated by source currency
    select
        to_date(cycle, 'YY-Mon') as cycle_date,
        source_currency_code,
        case
            when product in ('Contractors') then 'ic'
            when product in ('EOR') then 'eor'
            when product in ('GP') then 'gp'
            else 'others'
        end as contract_aggregation,
        sum(source_amount) as lc_sold,
        sum(destination_amount) as usd_sold
    from {{ ref('fact_fx_orders') }}
    where
        kind = 'HEDGE'
        and status in ('Booked', 'Reconciled')
    group by all
),

base_destination as ( -- FX transactions aggregated by destination currency
    select
        to_date(cycle, 'YY-Mon') as cycle_date,
        destination_currency_code,
        case
            when product in ('Contractors') then 'ic'
            when product in ('EOR') then 'eor'
            when product in ('GP') then 'gp'
            else 'others'
        end as contract_aggregation,
        sum(destination_amount) as lc_bought,
        sum(source_amount) as usd_bought
    from {{ ref('fact_fx_orders') }}
    where
        kind = 'HEDGE'
        and status in ('Booked', 'Reconciled')
    group by all
),

base_fx_hedge as ( -- join source and destination transactions per currency and month
    select
        coalesce(d.cycle_date, s.cycle_date) as cycle_date,
        coalesce(s.source_currency_code, d.destination_currency_code) as currency,
        coalesce(s.contract_aggregation, d.contract_aggregation) as contract_aggregation,
        s.lc_sold,
        s.usd_sold,
        d.lc_bought,
        d.usd_bought,
        coalesce(d.lc_bought, 0) - coalesce(s.lc_sold, 0) as hedge_lc,
        case
        -- if FX operation is USD, calculate it in LC
            when currency = 'USD' then coalesce(s.lc_sold, 0) - coalesce(d.lc_bought, 0)
            else coalesce(s.usd_sold, 0) - coalesce(d.usd_bought, 0)
        end as hedge_usd
    from base_destination as d
        full outer join base_source as s
            on
                d.cycle_date = s.cycle_date
                and d.destination_currency_code = s.source_currency_code
                and coalesce(d.contract_aggregation, 'others') = coalesce(s.contract_aggregation, 'others')
),

base_rates as ( -- end of month rate for each currency
    select
        fx.date,
        fx.source_currency,
        fx.destination_currency,
        case
            when fx.provider = 'XE' then 1
            else 99
        end as provider_priotization,
        row_number() over (partition by fx.date, fx.destination_currency order by provider_priotization asc, fx.rate asc) as rn,
        fx.rate

    from {{ ref('stg_deel_fx_rate_mesh__exchange_rates') }} as fx
    where
        -- last day of the only OR max date in current month
        last_day(fx.date) = fx.date
        or fx.date = (select max(fx2.date) from {{ ref('stg_deel_fx_rate_mesh__exchange_rates') }} as fx2)
    qualify
        -- In cases with many providers for the destination currency, it will prioritize the XE provider and return only one rate per day
        rn = 1
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['base.currency', 'base.date', 'base.contract_aggregation']) }} as fx_monthly_activity_id,
        -- Strings
        base.currency,
        base.contract_aggregation,
        -- Numerics
        round((coalesce(bip.sum_of_payment_amount_, 0) - coalesce(bic.sum_amount_, 0)), 1) as pay_in_lc,
        round((coalesce(bic.sum_amount_usd_, 0) - coalesce(bip.sum_of_payment_amount_usd_, 0)), 1) as pay_in_usd,
        round((coalesce(biw.sum_of_initial_withdrawal_amount_, 0) - coalesce(bwc.sum_of_total_cashout_lc_, 0)), 1) as withdrawal_lc,
        round((coalesce(bwc.sum_of_total_cashout_usd_, 0) - coalesce(biw.sum_of_initial_withdrawal_amount_usd_, 0)), 1) as withdrawal_usd,
        coalesce(round(bfh.lc_sold, 1), 0) as lc_sold,
        coalesce(round(bfh.usd_bought, 1), 0) as usd_bought,
        coalesce(round(bfh.lc_bought, 1), 0) as lc_bought,
        coalesce(round(bfh.usd_sold, 1), 0) as usd_sold,
        coalesce(round(bfh.hedge_lc, 1), 0) as hedge_lc,
        coalesce(round(bfh.hedge_usd, 1), 0) as hedge_usd,
        br.rate as eom_rate,
        pay_in_lc + withdrawal_lc + coalesce(hedge_lc, 0) as total_fx_lc,
        pay_in_usd + withdrawal_usd + coalesce(hedge_usd, 0) as total_fx_usd,
        round(div0(total_fx_lc, eom_rate) + total_fx_usd, 2) as fx_pnl,

        -- Booleans
        -- Timestamps
        -- Dates
        base.date as month
        -- Semi-structured data

    from all_dates_currency_contracts as base
        left join base_invoices_currency as bic
            on
                base.currency = bic.currency
                and base.date = bic.paid_date
                and coalesce(base.contract_aggregation, 'others') = coalesce(bic.contract_aggregation, 'others')
        left join base_invoices_payment_currency as bip
            on
                base.currency = bip.currency
                and base.date = bip.paid_date
                and coalesce(base.contract_aggregation, 'others') = coalesce(bip.contract_aggregation, 'others')
        left join base_initial_withdrawal as biw
            on
                base.currency = biw.currency
                and base.date = biw.paid_date
                and coalesce(base.contract_aggregation, 'others') = coalesce(biw.contract_aggregation, 'others')
        left join base_withdrawal_cashout as bwc
            on
                base.currency = bwc.currency
                and base.date = bwc.paid_date
                and coalesce(base.contract_aggregation, 'others') = coalesce(bwc.contract_aggregation, 'others')
        left join base_fx_hedge as bfh
            on
                base.currency = bfh.currency
                and base.date = bfh.cycle_date
                and coalesce(base.contract_aggregation, 'others') = coalesce(bfh.contract_aggregation, 'others')
        left join base_rates as br
            on
                date_trunc(month, base.date) = date_trunc(month, br.date)
                and base.currency = br.destination_currency
)

select * from final
