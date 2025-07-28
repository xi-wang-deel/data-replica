update analytics.rpt_treasury.rpt_treasury_liquidity_daily_history as target
set
    target.amount_usd = -source.amount_expected_payouts_usd,
    target.amount_with_sign_usd = source.amount_expected_payouts_usd,
    target.amount_eod_fx_with_sign_usd = -source.amount_expected_payouts_usd,
    target.amount_eod_fx_usd = source.amount_expected_payouts_usd

from (
    with date as (
        select date
        from analytics.utils.dim_date
        where dim_date.date between '2025-05-01' and '2025-07-25'
    ),

    packages_by_day as (
        select *
        from date as d
            left join transformation.deel_employment.deel_employment__payout_packages_snapshot as s
                on d.date >= s.dbt_valid_from and d.date < s.dbt_valid_to
    ),

    payment_requests as (
        select
            beneficiary_id,
            payroll_event_id,
            boolor_agg(iff(status = 'SUCCEEDED', true, false)) as has_suceeded_payment_request,
            min(iff(status = 'SUCCEEDED', request_initiated_at, null)) as first_suceeded_payment_request,
            max(amount_usd) as amount_usd
        from analytics.payments.fact_payment_requests
        group by all
    ),

    expected_payout as (
        select
            date,
            case
                when pp.payout_type in ('GP_SALARY', 'GP_OFFCYCLE') then 'gp_monthly_expected_payouts_usd'
                when pp.payout_type in ('EOR_SALARY', 'EOR_OFFCYCLE') then 'eor_monthly_expected_payouts_usd'
                when pp.payout_type in ('CORPORATE_LIABILITIES', 'GP_LIABILITIES', 'EOR_LIABILITIES') then 'liability_monthly_expected_payouts_usd'
            end as entity_name,
            date_trunc('month', created_at) as created_month,
            round(sum(iff(pr.has_suceeded_payment_request = false or first_suceeded_payment_request > date, pr.amount_usd, 0)), 2)
                as amount_expected_payouts_usd
        from packages_by_day as pp
            left join transformation.fintech.int_forex as fx
                on pp.currency = fx.to_currency and pp.created_at::date = fx.conversion_date
            left join analytics.payroll.fact_payroll_cycles as pc
                on pp.payroll_event_id = pc.payroll_event_id
            left join payment_requests as pr
                on pp.payroll_event_id = pr.payroll_event_id
        where
            pp.deleted_at is null
            and pp.status in ('CREATED', 'IN_PROGRESS')
            and pp.informational_status in ('EXECUTIONAL')
            and pc.experience_type not in ('PEO')
            and created_at between '2025-05-01' and '2025-07-01'
        group by all
    )

    select * from expected_payout
) as source
where
    lower(target.entity_name) = source.entity_name
    and target.saved_at = source.date
    and date_trunc('month', target.date) = source.created_month;
