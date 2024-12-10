-- rpt_treasury_liquidity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    enabled = false,
    schema = 'treasury',
    tags = ['hourly']
) }}

-- cash components
with cash_base as (
    select
        date_trunc(month, bal.date) as month,
        sum(bal.usd_balance) as total_cash,
        sum(
            case
                when
                    bal.currency in ('AMD', 'ALL', 'BAM', 'INR', 'IDR', 'PHP', 'TWD', 'KRW', 'RWF', 'COP', 'BOB', 'ARS', 'BRL', 'RUB', 'CNY', 'UAY')
                    then bal.usd_balance
            end
        ) as exotic_currency_accounts,

        sum(case
            when bal.financial_account_id in (
                8455, 8456, 5541, 5546, 5543, 4969, 5544, 5542, 5545, 4970, 5547, 4019,
                4020, 4016, 4018, 4015, 4014, 4021, 4012, 4013, 4022, 4011, 4024, 4017, 4023, 4025
            ) then bal.usd_balance
        end) as notional_pool_accounts,
        sum(case when acc.financial_account_id in (482, 480, 1001) then bal.usd_balance end) as short_term_investments,
        sum(case when acc.account_type = 'Investments' and acc.financial_account_id not in (482, 480, 1001) then bal.usd_balance end)
            as medium_long_term_investments,
        sum(case when acc.account_type = 'Local Bank' then bal.usd_balance end) as local_bank_accounts,
        sum(case when acc.account_type = 'PSP' then bal.usd_balance end) as psp_accounts

    from {{ ref('fact_last_treasury_balance_per_day') }} as bal
        left join {{ ref('dim_treasury_account') }} as acc
            on bal.financial_account_id = acc.financial_account_id
    where bal.balance_monthly_phase = 'Last'
    group by 1
),


-- liability components
liability_base as (
    select
        month,
        eor_usd_amount_out,
        contractor_usd_amount_out,
        gp_usd_amount_out,
        tms_taxes_and_exp_usd_amount_out,
        tms_ap_usd_amount_out
    from {{ ref('rpt_cash_burn') }}
    order by 1
),

-- ic debt
max_ic_balance_dates as (
    select distinct
        profile_id,
        max(balance_date) over (partition by profile_id) as max_date
    from {{ ref('contractor_balances_daily') }}
),

ic_outstanding as (
    select
        b.balance_date,
        b.balance_eod_usd
    from {{ ref('contractor_balances_daily') }} as b
        left join {{ ref('dim_date') }} as d
            on b.balance_date = d.date
        left join max_ic_balance_dates as md
            on
                b.balance_date = md.max_date
                and b.profile_id = md.profile_id
    where
        d.is_month_last_day_or_now = true
        or md.max_date is not null
),

ic_outstanding_aggregated as (
    select
        date_trunc(month, balance_date) as month,
        sum(balance_eod_usd) as ic_debt
    from ic_outstanding
    group by 1
),

-- deposits
deposits_outstanding as (
    select
        date_trunc(month, transacted_date) as month,
        sum(case when transaction_type = 'deposit' then invoice_amount_usd_todays_fx_rate else 0 end) as deposit_in,
        sum(case when transaction_type = 'refund' then abs(invoice_amount_usd_todays_fx_rate) else 0 end) as deposit_out,
        coalesce(sum(invoice_amount_usd_todays_fx_rate), 0) as monthly_deposits,
        sum(monthly_deposits) over (order by month) as deposit_usd_running_bal
    from {{ ref('deposit_liabilities') }}
    group by 1
),

--expected eor payouts
expected_eor as (
    select
        round(sum(pp.amount / fx.fx_rate), 2) as amount_usd,
        pp.due_date as due_date
    from {{ ref('stg_deel_employment__payout_packages') }} as pp
        left join {{ ref('int_forex') }} as fx
            on
                pp.currency = fx.to_currency
                and pp.created_at::date = fx.conversion_date
        left join {{ ref('fact_payroll_cycles') }} as pc
            on pp.payroll_event_id = pc.payroll_event_id
    where
        pp.deleted_at is null
        and pp.status in ('CREATED', 'IN_PROGRESS')
        and pp.payout_type in ('EOR_LIABILITIES', 'EOR_OFFCYCLE', 'EOR_SALARY')
        and pp.informational_status in ('EXECUTIONAL')
        and pc.experience_type not in ('PEO')
    group by all
),

eor_expected_payouts as (
    select
        date_trunc(month, due_date) as month,
        sum(amount_usd) as expected_eor_payouts_usd
    from expected_eor
    group by 1
),

-- expected gp payouts
expected_gp as (
    select
        round(sum(pp.amount / fx.fx_rate), 2) as amount_usd,
        pp.due_date as due_date
    from {{ ref('stg_deel_employment__payout_packages') }} as pp
        left join {{ ref('int_forex') }} as fx
            on
                pp.currency = fx.to_currency
                and pp.created_at::date = fx.conversion_date
        left join {{ ref('fact_payroll_cycles') }} as pc
            on pp.payroll_event_id = pc.payroll_event_id
    where
        pp.deleted_at is null
        and pp.status in ('CREATED', 'IN_PROGRESS')
        and pp.payout_type in ('GP_LIABILITIES', 'GP_SALARY', 'GP_OFFCYCLE')
        and pp.informational_status in ('EXECUTIONAL')
        and pc.experience_type not in ('PEO')
    group by all
),

gp_expected_payouts as (
    select
        date_trunc(month, due_date) as month,
        sum(amount_usd) as expected_gp_payouts_usd
    from expected_gp
    group by 1
),

pending_payments as (
    select
        date_trunc(month, date) as month,
        sum(case when overdue_days_cnt <= 30 then round(amount_usd, 2) end) as pending_invoice_payments_usd -- 30 days or less overdue
    from {{ ref('fact_credit_control') }}
    where is_month_last_day_or_now = 1
    group by 1
),

final as (
    select

        -- cash
        cb.total_cash,
        cb.exotic_currency_accounts,
        cb.notional_pool_accounts,
        cb.short_term_investments,
        cb.medium_long_term_investments,
        cb.local_bank_accounts,
        cb.psp_accounts,
        pp.pending_invoice_payments_usd,

        -- liabilities
        coalesce(eor.expected_eor_payouts_usd, 0) as expected_eor_payouts_usd,
        b.eor_usd_amount_out,
        b.contractor_usd_amount_out,
        coalesce(gp.expected_gp_payouts_usd, 0) as expected_gp_payouts_usd,
        b.gp_usd_amount_out,
        b.tms_taxes_and_exp_usd_amount_out,
        b.tms_ap_usd_amount_out,
        d.deposit_in,
        d.deposit_out,
        d.deposit_usd_running_bal,
        icd.ic_debt,

        b.month
    from cash_base as cb
        left join liability_base as b
            on cb.month = b.month
        left join ic_outstanding_aggregated as icd
            on b.month = icd.month
        left join deposits_outstanding as d
            on b.month = d.month
        left join eor_expected_payouts as eor
            on b.month = eor.month
        left join gp_expected_payouts as gp
            on b.month = gp.month
        left join pending_payments as pp
            on b.month = pp.month
)

select *
from final
