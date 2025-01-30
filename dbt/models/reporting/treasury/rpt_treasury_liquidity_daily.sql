-- rpt_treasury_liquidity_daily

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
) }}

with load_dim_date as (
    select
        date,
        date_trunc('month', date) as month,
        is_month_last_day_or_now

    from {{ ref('dim_date') }}
    where date between '2020-01-01' and dateadd('month', 1, current_date)
),

-- cash components
cash_base as (
    select
        bal.date as date,
        sum(bal.usd_balance) as total_cash,
        sum(
            case
                when
                    bal.currency in ('AMD', 'ALL', 'BAM', 'INR', 'IDR', 'PHP', 'TWD', 'KRW', 'RWF', 'COP', 'BOB', 'ARS', 'BRL', 'RUB', 'CNY', 'UAY')
                    then bal.usd_balance
            end
        ) as exotic_currency_accounts,

        sum(case when acc.account_type = 'Global Bank' and acc.account_use = 'Cash Pooling - Deel Inc' then bal.usd_balance end)
            as notional_pool_accounts,
        sum(case when acc.financial_account_id in (482, 480, 1001) then bal.usd_balance end) as short_term_investments,
        sum(case when acc.account_type = 'Investments' and acc.financial_account_id not in (482, 480, 1001) then bal.usd_balance end)
            as medium_long_term_investments,
        sum(
            case
                when
                    acc.account_type = 'Local Bank' and not (acc.account_use like 'Corporate Account%' or acc.account_use like 'Equity Account%')
                    then bal.usd_balance
            end
        ) as local_bank_accounts,
        sum(case when acc.account_type = 'Global Bank' and acc.account_use like 'Pay In%' then bal.usd_balance end) as global_bank_payin_accounts,
        sum(
            case
                when
                    acc.account_type = 'Global Bank'
                    and (acc.account_use like 'Pay Out%' or acc.account_use like 'Client Money%' or acc.account_use like 'EOR Refunds%')
                    then bal.usd_balance
            end
        ) as global_bank_payout_accounts,
        sum(case when acc.account_type = 'PSP' and acc.account_use != 'FBO' then bal.usd_balance end) as psp_accounts,
        sum(case when acc.account_type = 'PSP' and acc.account_use = 'FBO' then bal.usd_balance end) as fbo_accounts,
        sum(
            case
                when
                    acc.account_type in ('Local Bank', 'Global Bank')
                    and (acc.account_use like 'Corporate Account%' or acc.account_use like 'Equity Account%')
                    then bal.usd_balance
            end
        ) as corporate_accounts

    from {{ ref('fact_last_treasury_balance_per_day') }} as bal
        left join {{ ref('dim_treasury_account') }} as acc
            on bal.financial_account_id = acc.financial_account_id
    group by all
),

balance_diff_cash_base as (
    select
        bal_diff.balance_at::date as date,
        sum(-bal_diff.balance_diff_usd) as bal_diff_total_cash,
        sum(case when acc.account_type = 'Global Bank' and acc.account_use = 'Cash Pooling - Deel Inc' then bal_diff.balance_diff_usd end)
            as bal_diff_notional_pool_accounts,
        sum(case when acc.financial_account_id in (482, 480, 1001) then -bal_diff.balance_diff_usd end) as bal_diff_short_term_investments,
        sum(case when acc.account_type = 'Investments' and acc.financial_account_id not in (482, 480, 1001) then -bal_diff.balance_diff_usd end)
            as bal_diff_medium_long_term_investments,
        sum(
            case
                when
                    acc.account_type = 'Local Bank'
                    and not (acc.account_use like 'Corporate Account%' or acc.account_use like 'Equity Account%')
                    then -bal_diff.balance_diff_usd
            end
        ) as bal_diff_local_bank_accounts,
        sum(case when acc.account_type = 'Global Bank' and acc.account_use = 'Pay In%' then -bal_diff.balance_diff_usd end)
            as bal_diff_global_bank_payin_accounts,
        sum(
            case
                when
                    acc.account_type = 'Global Bank'
                    and (acc.account_use like 'Pay Out%' or acc.account_use like 'Client Money%' or acc.account_use like 'EOR Refunds%')
                    then -bal_diff.balance_diff_usd
            end
        ) as bal_diff_global_bank_payout_accounts,
        sum(case when acc.account_type = 'PSP' and acc.account_use != 'FBO' then -bal_diff.balance_diff_usd end) as bal_diff_psp_accounts,
        sum(case when acc.account_type = 'PSP' and acc.account_use = 'FBO' then -bal_diff.balance_diff_usd end) as bal_diff_fbo_accounts,
        sum(
            case
                when
                    acc.account_type in ('Local Bank', 'Global Bank')
                    and (acc.account_use like 'Corporate Account%' or acc.account_use like 'Equity Account%')
                    then -bal_diff.balance_diff_usd
            end
        ) as bal_diff_corporate_accounts

    from {{ ref('fact_treasury_account_balance_diffs') }} as bal_diff
        left join {{ ref('dim_treasury_account') }} as acc
            on bal_diff.financial_account_id = acc.financial_account_id
    group by all
),

total_balance_diff_cash_base as (
    select
        *,
        bal_diff_notional_pool_accounts
        + bal_diff_short_term_investments
        + bal_diff_medium_long_term_investments
        + bal_diff_local_bank_accounts
        + bal_diff_global_bank_payin_accounts
        + bal_diff_global_bank_payout_accounts
        + bal_diff_psp_accounts
        + bal_diff_fbo_accounts
        + bal_diff_corporate_accounts as bal_diff_total_cash_base

    from balance_diff_cash_base
),

-- liability components
liability_base as (
    select
        date_trunc(day, created_at) as date,
        sum(iff(contract_type = 'eor', amount_usd, 0)) as eor_usd_amount_out,
        sum(iff(contract_type = 'ic', amount_usd, 0)) as contractor_usd_amount_out,
        sum(iff(contract_type = 'gp', amount_usd, 0)) as gp_usd_amount_out,
        sum(iff(cash_category_l3 = 'taxes_and_exp', amount_usd, 0)) as tms_taxes_and_exp_usd_amount_out,
        sum(iff(cash_category_l3 = 'account_payable', amount_usd, 0)) as tms_ap_usd_amount_out
    from {{ ref('int_treasury_cash_classified') }}
    where
        direction = 'OUTGOING'
        and cash_category_l1 not in ('intercompany')
    group by all
),

-- liability components monthly
liability_base_monthly as (
    select
        date_trunc('month', created_at) as month,
        sum(iff(cash_category_l3 = 'account_payable', amount_usd, 0)) as tms_ap_usd_monthly_amount_out
    from {{ ref('int_treasury_cash_classified') }}
    where
        direction = 'OUTGOING'
        and cash_category_l1 not in ('intercompany')
    group by all
),

ic_balance as (
    select
        balance_date as date,
        sum(balance_eod_usd) as ic_balance_usd

    from {{ ref('contractor_balances_daily') }}
    group by all
),

-- deposits
deposits_outstanding as (
    select
        transacted_date as date,
        sum(case when transaction_type = 'deposit' then invoice_amount_usd_todays_fx_rate else 0 end) as deposit_in,
        sum(case when transaction_type = 'refund' then abs(invoice_amount_usd_todays_fx_rate) else 0 end) as deposit_out,
        coalesce(sum(invoice_amount_usd_todays_fx_rate), 0) as daily_deposits,
        sum(daily_deposits) over (order by date) as deposit_usd_running_bal

    from {{ ref('deposit_liabilities') }}
    group by all
),

--eor payouts
pre_compute_eor_payouts as (
    select
        pp.due_date as due_date,
        round(sum(pp.amount / fx.fx_rate), 2) as amount_expected_payouts_usd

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

eor_payouts as (
    select
        due_date as date,
        sum(amount_expected_payouts_usd) as eor_expected_payouts_usd

    from pre_compute_eor_payouts
    group by all
),

eor_payouts_monthly as (
    select
        date_trunc('month', due_date) as month,
        sum(amount_expected_payouts_usd) as eor_monthly_expected_payouts_usd

    from pre_compute_eor_payouts
    group by all
),

-- expected gp payouts
pre_compute_gp_payouts as (
    select
        pp.due_date as due_date,
        round(sum(pp.amount / fx.fx_rate), 2) as amount_expected_payouts_usd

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

gp_payouts as (
    select
        due_date as date,
        sum(amount_expected_payouts_usd) as gp_expected_payouts_usd

    from pre_compute_gp_payouts
    group by all
),

gp_payouts_monthly as (
    select
        date_trunc('month', due_date) as month,
        sum(amount_expected_payouts_usd) as gp_monthly_expected_payouts_usd

    from pre_compute_gp_payouts
    group by all
),

pending_payments as (
    select
        date as date,
        is_month_last_day_or_now,
        sum(case when overdue_days_cnt <= 30 then round(amount_usd, 2) end) as pending_invoice_payments_usd -- 30 days or less overdue

    from {{ ref('fact_credit_control') }}
    group by all
),

manual_adjustments as (
    select
        adjustment_date as date,
        sum(amount_usd) as manual_adjustment_amount_usd

    from {{ ref('liquidity_manual_adjustments') }}
    where is_entry_valid = true
    group by all
),

final as (
    select
        -- date
        ldd.date,

        -- eom identifiers
        ldd.is_month_last_day_or_now,

        -- cash base
        cb.total_cash,
        cb.exotic_currency_accounts,
        cb.notional_pool_accounts,
        cb.short_term_investments,
        cb.medium_long_term_investments,
        cb.global_bank_payin_accounts,
        cb.global_bank_payout_accounts,
        cb.local_bank_accounts,
        cb.psp_accounts,
        cb.fbo_accounts,
        cb.corporate_accounts,

        -- Balance diff
        bd.bal_diff_total_cash,
        bd.bal_diff_notional_pool_accounts,
        bd.bal_diff_short_term_investments,
        bd.bal_diff_medium_long_term_investments,
        bd.bal_diff_global_bank_payin_accounts,
        bd.bal_diff_global_bank_payout_accounts,
        bd.bal_diff_local_bank_accounts,
        bd.bal_diff_psp_accounts,
        bd.bal_diff_fbo_accounts,
        bd.bal_diff_corporate_accounts,
        bd.bal_diff_total_cash_base,

        -- pending payments
        pp.pending_invoice_payments_usd,

        -- liabilities
        b.tms_taxes_and_exp_usd_amount_out,
        b.tms_ap_usd_amount_out,
        lbm.tms_ap_usd_monthly_amount_out,

        -- eor payouts
        b.eor_usd_amount_out,
        coalesce(eor.eor_expected_payouts_usd, 0) as eor_expected_payouts_usd,
        coalesce(epm.eor_monthly_expected_payouts_usd, 0) as eor_monthly_expected_payouts_usd,

        -- gp payouts
        b.gp_usd_amount_out,
        coalesce(gp.gp_expected_payouts_usd, 0) as gp_expected_payouts_usd,
        coalesce(gpm.gp_monthly_expected_payouts_usd, 0) as gp_monthly_expected_payouts_usd,

        -- deposit outstanding
        d.deposit_in,
        d.deposit_out,
        d.deposit_usd_running_bal,

        -- ic payouts
        b.contractor_usd_amount_out,
        ic.ic_balance_usd,

        -- manual adjustments
        ma.manual_adjustment_amount_usd

    from load_dim_date as ldd
        left join cash_base as cb
            on ldd.date = cb.date
        left join total_balance_diff_cash_base as bd
            on ldd.date = bd.date
        left join liability_base as b
            on ldd.date = b.date
        left join liability_base_monthly as lbm
            on ldd.month = lbm.month
        left join ic_balance as ic
            on ldd.date = ic.date
        left join deposits_outstanding as d
            on ldd.date = d.date
        left join eor_payouts as eor
            on ldd.date = eor.date
        left join eor_payouts_monthly as epm
            on ldd.month = epm.month
        left join gp_payouts as gp
            on ldd.date = gp.date
        left join gp_payouts_monthly as gpm
            on ldd.month = gpm.month
        left join pending_payments as pp
            on ldd.date = pp.date
        left join manual_adjustments as ma
            on b.date = ma.date
)

select * from final
