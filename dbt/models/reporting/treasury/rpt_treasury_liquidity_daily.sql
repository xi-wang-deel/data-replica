-- rpt_treasury_liquidity_daily

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
) }}

{% set assets_list = ['notional_pool_accounts',
                        'short_term_investments',
                        'medium_long_term_investments',
                        'local_bank_accounts',
                        'corporate_accounts',
                        'global_bank_payout_accounts',
                        'global_bank_payin_accounts',
                        'psp_accounts',
                        'fbo_accounts'] %}

{% set payout_packages = [
    {
        'name': 'eor',
        'payout_types': ['EOR_OFFCYCLE', 'EOR_SALARY', 'EOR_BENEFITS']
    },
    {
        'name': 'gp',
        'payout_types': ['GP_OFFCYCLE', 'GP_SALARY', 'GP_BENEFITS']
    },
    {
        'name': 'liabilities',
        'payout_types': ['GP_LIABILITIES', 'EOR_LIABILITIES', 'CORPORATE_LIABILITIES']
    }
] %}

with load_dim_date as (
    select
        date,
        date_trunc('month', date) as month,
        is_month_last_day_or_now,
        to_timestamp_ntz(concat(date, ' 23:00'), 'YYYY-MM-DD HH24:MI') as datetime

    from {{ ref('dim_date') }}
    where date between '2020-01-01' and dateadd('month', 1, current_date)
),

load_last_balance_per_day as (
    select
        bal.*,
        acc.account_type,
        acc.account_use,
        div0(bal.balance, coalesce(eod_fx.rate, div0(bal.balance, bal.usd_balance))) as eod_fx_usd_balance, -- We convert the balance using EOD balance, if not available, we compute it using account balance.
        iff(
            bal.currency in ('AMD', 'ALL', 'BAM', 'INR', 'IDR', 'PHP', 'TWD', 'KRW', 'RWF', 'COP', 'BOB', 'ARS', 'BRL', 'RUB', 'CNY', 'UAY'),
            true,
            false
        ) as is_exotic_currency_account,
        case
            when acc.account_type = 'Global Bank' and acc.account_use = 'Cash Pooling - Deel Inc' then 'notional_pool_accounts'
            when acc.financial_account_id in (482, 480, 1001) then 'short_term_investments'
            when acc.account_type = 'Investments' and acc.financial_account_id not in (482, 480, 1001) then 'medium_long_term_investments'
            when
                acc.account_type = 'Local Bank' and not
                (acc.account_use like 'Corporate Account%' or acc.account_use like 'Equity Account%') then 'local_bank_accounts'
            when
                acc.account_type in ('Local Bank', 'Global Bank')
                and (acc.account_use like 'Corporate Account%' or acc.account_use like 'Equity Account%') then 'corporate_accounts'
            when acc.account_type = 'Global Bank' and acc.account_use like 'Pay In%' then 'global_bank_payin_accounts'
            when
                acc.account_type = 'Global Bank'
                and (
                    acc.account_use like 'Pay Out%'
                    or acc.account_use like 'Client Money%'
                    or acc.account_use like 'EOR Refunds%'
                    or acc.account_use = 'FBO'
                )
                then 'global_bank_payout_accounts'
            when acc.account_type = 'PSP' and acc.account_use != 'FBO' then 'psp_accounts'
            when acc.account_type = 'PSP' and acc.account_use = 'FBO' then 'fbo_accounts'

        end as account_assignation

    from {{ ref('fact_last_treasury_balance_per_day') }} as bal
        left join {{ ref('dim_treasury_account') }} as acc
            on bal.financial_account_id = acc.financial_account_id
        left join {{ ref('stg_deel_fx_rate_mesh__exchange_rates') }} as eod_fx
            on eod_fx.provider = 'XE' and bal.date = eod_fx.date and eod_fx.source_currency = 'USD' and bal.currency = eod_fx.destination_currency
),

-- cash components
cash_base as (
    select
        date as date,
        -- Total cash
        sum(usd_balance) as total_cash,
        sum(eod_fx_usd_balance) as total_cash_eod_fx,

        -- Exotic currency accounts
        sum(iff(is_exotic_currency_account = true, usd_balance, 0)) as exotic_currency_accounts,
        sum(iff(is_exotic_currency_account = true, eod_fx_usd_balance, 0)) as exotic_currency_accounts_eod_fx,

        {% for asset_name in assets_list %}
            sum(iff(account_assignation = '{{ asset_name }}', usd_balance, 0)) as {{ asset_name }},
            sum(iff(account_assignation = '{{ asset_name }}', eod_fx_usd_balance, 0)) as {{ asset_name }}_eod_fx{% if not loop.last %},
            {% endif %}
        {% endfor %}

    from load_last_balance_per_day
    group by all
),

balance_diff_cash_base as (
    select
        bal_diff.balance_at::date as date,

        -- Total cash
        sum(-bal_diff.balance_diff_usd) as bal_diff_total_cash,

        -- Exotic currency accounts
        sum(iff(bal.is_exotic_currency_account = true, -bal_diff.balance_diff_usd, 0)) as bal_diff_exotic_currency_accounts,

        {% for asset_name in assets_list %}
            sum(iff(bal.account_assignation = '{{ asset_name }}', -bal_diff.balance_diff_usd, 0)) as bal_diff_{{ asset_name }}{% if not loop.last %},
            {% endif %}
        {% endfor %}

    from load_last_balance_per_day as bal
        left join {{ ref('fact_treasury_account_balance_diffs') }} as bal_diff
            on bal.financial_account_id = bal_diff.financial_account_id and bal.date = bal_diff.balance_at::date
    group by all
),

total_balance_diff_cash_base as (
    select
        *,
        {% for asset_name in assets_list %}
            bal_diff_{{ asset_name }}
            {% if not loop.last %}
                +
            {% endif %}
        {% endfor %} as bal_diff_total_cash_base

    from balance_diff_cash_base
),

-- liability components
liability_base as (
    select
        date_trunc(day, created_at) as date,
        sum(iff(cash_category_l3 = 'taxes_and_exp', amount_usd, 0)) as tms_taxes_and_exp_usd_amount_out,
        sum(iff(cash_category_l3 = 'account_payable', amount_usd, 0)) as tms_ap_usd_amount_out
    from {{ ref('int_treasury_cash_classified') }}
    where
        direction = 'OUTGOING'
        and cash_category_l1 not in ('intercompany')
    group by all
),

--ic payout withdrawal model
ic_withdrawal as (
    select
        date_trunc(day, tms_transaction_date) as date,
        sum(initial_withdrawal_amount_usd) as contractor_usd_amount_out
    from {{ ref('int_contractor_withdrawals_fintech_margin') }}
    group by 1
),

--eor gp payout FPR model
eor_gp_payout as (
    select
        date_trunc(day, request_initiated_at) as date,
        sum(iff(payout_type in ('EOR_SALARY', 'EOR_OFFCYCLE'), amount_usd, 0)) as eor_usd_amount_out,
        sum(iff(payout_type in ('GP_SALARY', 'GP_OFFCYCLE'), amount_usd, 0)) as gp_usd_amount_out
    from {{ ref('fact_payment_requests') }}
    where status = 'SUCCEEDED'
    group by 1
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
daily_deposits as (
    select
        accounting_transaction_at::date as date,
        sum(case when transaction_type = 'deposit' then amount_usd else 0 end) as deposit_in,
        sum(case when transaction_type = 'refund' then abs(amount_usd) else 0 end) as deposit_out,
        coalesce(sum(amount_usd), 0) as daily_change

    from {{ ref('deposits') }}
    group by all
),

deposits_outstanding as (
    select
        d.date,
        dep.deposit_in,
        dep.deposit_out,
        dep.daily_change,
        sum(coalesce(dep.daily_change, 0)) over (order by d.date) as deposit_usd_running_bal

    from load_dim_date as d
    left join daily_deposits as dep on d.date=dep.date
),

payment_requests as (
    select
        beneficiary_id,
        payroll_event_id,
        boolor_agg(iff(status = 'SUCCEEDED', true, false)) as has_suceeded_payment_request,
        max(amount_usd) as amount_usd

    from {{ ref('fact_payment_requests') }}
    group by all
),

-- eor payouts as
payout_packages as (
    select
        d.date,
        pps.dbt_valid_from,
        pps.dbt_valid_to,
        round((pps.amount / fx.fx_rate), 2) as amount_expected_payouts_usd,
        pps.payout_type

    from load_dim_date as d
        left join {{ ref('deel_employment__payout_packages_snapshot') }} as pps
            on
                d.datetime > pps.dbt_valid_from
                and d.datetime < pps.dbt_valid_to
        left join {{ ref('int_forex') }} as fx
            on
                pps.currency = fx.to_currency
                and pps.created_at::date = fx.conversion_date
        left join {{ ref('fact_payroll_cycles') }} as pc
            on pps.payroll_event_id = pc.payroll_event_id
    where
        pps.deleted_at is null
        and pps.status not in ('CREATED', 'IN_PROGRESS')
        and pps.informational_status in ('EXECUTIONAL')
        and pc.experience_type not in ('PEO')
),

{% for iter in payout_packages %}
    {{ iter.name }}_payout_packages as (
        select
            date,
            sum(amount_expected_payouts_usd) as amount_expected_payouts_usd
        from payout_packages
        where
            payout_type in (
                {% for payout_type in iter.payout_types %}
                    '{{ payout_type }}'{% if not loop.last %}, {% endif %}
                {% endfor %}
            )
        group by all
    ),
{% endfor %}

payment_requests as (
    select
        beneficiary_id,
        payroll_event_id,
        boolor_agg(iff(status = 'SUCCEEDED', true, false)) as has_suceeded_payment_request,
        max(amount_usd) as amount_usd

    from {{ ref('fact_payment_requests') }}
    group by all
),

--eor payouts
pre_compute_eor_payouts as (
    select
        pp.created_at::date as created_date,
        round(sum(iff(pr.has_suceeded_payment_request = false, pr.amount_usd, 0)), 2) as amount_expected_payouts_usd

    from {{ ref('stg_deel_employment__payout_packages') }} as pp
        left join {{ ref('int_forex') }} as fx
            on
                pp.currency = fx.to_currency
                and pp.created_at::date = fx.conversion_date
        left join {{ ref('fact_payroll_cycles') }} as pc
            on pp.payroll_event_id = pc.payroll_event_id
        left join payment_requests as pr
            on pr.payroll_event_id = pp.payroll_event_id
    where
        pp.deleted_at is null
        and pp.status in ('CREATED', 'IN_PROGRESS')
        and pp.payout_type in ('EOR_OFFCYCLE', 'EOR_SALARY')
        and pp.informational_status in ('EXECUTIONAL')
        and pc.experience_type not in ('PEO')
    group by all
),

eor_payouts_monthly as (
    select
        date_trunc('month', created_date) as month,
        sum(amount_expected_payouts_usd) as eor_monthly_expected_payouts_usd

    from pre_compute_eor_payouts
    group by all
),

-- expected gp payouts
pre_compute_gp_payouts as (
    select
        pp.created_at::date as created_date,
        round(sum(iff(pr.has_suceeded_payment_request = false, pr.amount_usd, 0)), 2) as amount_expected_payouts_usd

    from {{ ref('stg_deel_employment__payout_packages') }} as pp
        left join {{ ref('int_forex') }} as fx
            on
                pp.currency = fx.to_currency
                and pp.created_at::date = fx.conversion_date
        left join {{ ref('fact_payroll_cycles') }} as pc
            on pp.payroll_event_id = pc.payroll_event_id
        left join payment_requests as pr
            on pr.payroll_event_id = pp.payroll_event_id
    where
        pp.deleted_at is null
        and pp.status in ('CREATED', 'IN_PROGRESS')
        and pp.payout_type in ('GP_SALARY', 'GP_OFFCYCLE')
        and pp.informational_status in ('EXECUTIONAL')
        and pc.experience_type not in ('PEO')
    group by all
),

gp_payouts_monthly as (
    select
        date_trunc('month', created_date) as month,
        sum(amount_expected_payouts_usd) as gp_monthly_expected_payouts_usd

    from pre_compute_gp_payouts
    group by all
),

-- expected gp payouts
pre_compute_liability_payouts as (
    select
        pp.created_at::date as created_date,
        round(sum(iff(pr.has_suceeded_payment_request = false, pr.amount_usd, 0)), 2) as amount_expected_payouts_usd

    from {{ ref('stg_deel_employment__payout_packages') }} as pp
        left join {{ ref('int_forex') }} as fx
            on
                pp.currency = fx.to_currency
                and pp.created_at::date = fx.conversion_date
        left join {{ ref('fact_payroll_cycles') }} as pc
            on pp.payroll_event_id = pc.payroll_event_id
        left join payment_requests as pr
            on pr.payroll_event_id = pp.payroll_event_id
    where
        pp.deleted_at is null
        and pp.status in ('CREATED', 'IN_PROGRESS')
        and pp.payout_type in ('CORPORATE_LIABILITIES', 'GP_LIABILITIES', 'EOR_LIABILITIES')
        and pp.informational_status in ('EXECUTIONAL')
        and pc.experience_type not in ('PEO')
    group by all
),

liability_payouts_monthly as (
    select
        date_trunc('month', created_date) as month,
        sum(amount_expected_payouts_usd) as liability_monthly_expected_payouts_usd

    from pre_compute_liability_payouts
    group by all
),

pending_payments as (
    select
        reporting_date as date,
        sum(case when days_overdue <= 30 then round(amount_usd, 2) end) as pending_invoice_payments_usd -- 30 days or less overdue

    from {{ ref('int_cached_overdue_invoices') }}
    where days_overdue <= 30
        and is_written_off = false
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
        cb.total_cash_eod_fx,
        cb.exotic_currency_accounts,
        cb.exotic_currency_accounts_eod_fx,
        cb.notional_pool_accounts,
        cb.notional_pool_accounts_eod_fx,
        cb.short_term_investments,
        cb.short_term_investments_eod_fx,
        cb.medium_long_term_investments,
        cb.medium_long_term_investments_eod_fx,
        cb.global_bank_payin_accounts,
        cb.global_bank_payin_accounts_eod_fx,
        cb.global_bank_payout_accounts,
        cb.global_bank_payout_accounts_eod_fx,
        cb.local_bank_accounts,
        cb.local_bank_accounts_eod_fx,
        cb.psp_accounts,
        cb.psp_accounts_eod_fx,
        cb.fbo_accounts,
        cb.fbo_accounts_eod_fx,
        cb.corporate_accounts,
        cb.corporate_accounts_eod_fx,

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
        coalesce(lpp.amount_expected_payouts_usd, 0) as liabilities_expected_payouts_usd,
        coalesce(lpm.liability_monthly_expected_payouts_usd, 0) as liabilities_monthly_expected_payouts_usd,

        -- eor payouts
        eorgp.eor_usd_amount_out,
        coalesce(eor.amount_expected_payouts_usd, 0) as eor_expected_payouts_usd,
        coalesce(epm.eor_monthly_expected_payouts_usd, 0) as eor_monthly_expected_payouts_usd,

        -- gp payouts
        eorgp.gp_usd_amount_out,
        coalesce(gp.amount_expected_payouts_usd, 0) as gp_expected_payouts_usd,
        coalesce(gpm.gp_monthly_expected_payouts_usd, 0) as gp_monthly_expected_payouts_usd,

        -- deposit outstanding
        d.deposit_in,
        d.deposit_out,
        d.deposit_usd_running_bal,

        -- ic payouts
        icw.contractor_usd_amount_out,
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
        left join ic_withdrawal as icw
            on ldd.date = icw.date
        left join eor_gp_payout as eorgp
            on ldd.date = eorgp.date
        left join liability_base_monthly as lbm
            on ldd.month = lbm.month
        left join liabilities_payout_packages as lpp
            on ldd.date = lpp.date
        left join ic_balance as ic
            on ldd.date = ic.date
        left join deposits_outstanding as d
            on ldd.date = d.date
        left join eor_payout_packages as eor
            on ldd.date = eor.date
        left join eor_payouts_monthly as epm
            on ldd.month = epm.month
        left join gp_payout_packages as gp
            on ldd.date = gp.date
        left join liability_payouts_monthly as lpm
            on ldd.month = lpm.month
        left join gp_payouts_monthly as gpm
            on ldd.month = gpm.month
        left join pending_payments as pp
            on ldd.date = pp.date
        left join manual_adjustments as ma
            on b.date = ma.date
)

select * from final
