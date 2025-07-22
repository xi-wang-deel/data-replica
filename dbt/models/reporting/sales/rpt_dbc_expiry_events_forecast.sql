-- rpt_dbc_expiry_events_forecast
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'dbc_expiries',
    unique_key = 'unique_key',
    tags = ['daily']
) }}

-- monthly expiry process: expire from 20th of last month to the 19th of the expiry month.
-- actual expiry occurs 1 day after the cutoff day (20th).
{% set expiry_cutoff_day = 19 %}

{% set pbc_transaction_types = ('PREPAID_BILLING_FUNDING', 'PREPAID_BILLING_DEBIT', 'PREPAID_BILLING_REFUND_CREDIT',
        'PREPAID_BILLING_EXPIRED_CREDIT', 'PREPAID_BILLING_REFUND') %}

with fee_balance_transactions as (
    select * from {{ ref('stg_deel_public__fee_balance_transactions') }}
),

invoices as (
    select * from {{ ref('int_child_invoices') }}
),

latest_dbc_expiry_date as (
    -- Latest batch dbc expiry invoices
    -- By invoicing process: expire from 20th of last month to the 19th of the expiry month.
    select
        date_trunc(month, t.created_at)::date as expiry_month,
        date_from_parts(year(expiry_month), month(expiry_month), {{ expiry_cutoff_day }}) as expiry_date_up_to,
        count(*) as count_expiries
    from fee_balance_transactions as t
        inner join invoices as i
            on t.invoice_id = i.invoice_id
    where
        t.type = 'PREPAID_BILLING_EXPIRED_CREDIT'
        and t.canceled_at is null
    group by all
    having count_expiries > 50
    qualify row_number() over (order by expiry_month desc) = 1
),

near_term_expiry_events as (
    -- near-term expiry events: include expiry events from on/after the latest batch expiry, until the end of 4 months away
    select
        e.unique_key,
        e.organization_id,
        e.expiry_event_type,
        e.has_no_contracts_remaining,
        e.dbc_expiry_date,
        e.dbc_expiry_amount
    from {{ ref('rpt_dbc_expiry_events') }} as e
        cross join latest_dbc_expiry_date as l
    where
        e.dbc_expiry_date > l.expiry_date_up_to
        and e.dbc_expiry_date <= l.expiry_date_up_to + interval '4 months'
),

org_last_month_credit_consumption as (
    -- estimate monthly usage by org last month: sum of debit transactions (amount < 0)
    select
        organization_id,
        date_trunc('month', created_at)::date as month,
        sum(abs(amount)) as last_month_credit_consumption,
        count(*) as count_debit_transactions
    from fee_balance_transactions
    where
        canceled_at is null
        and amount < 0
        and created_at >= date_trunc('month', current_date()) - interval '1 months'
        and created_at < date_trunc('month', current_date())
    group by all
),

future_spending_estimate as (
    -- estimate future spending based on last month's credit consumption
    select
        e.*,
        c.last_month_credit_consumption,

        -- calculate the next batch expiry date
        date_from_parts(
            year(e.dbc_expiry_date),
            month(e.dbc_expiry_date) + iff(day(e.dbc_expiry_date) <= {{ expiry_cutoff_day }}, 0, 1),
            {{ expiry_cutoff_day }} + 1
        )
            as next_batch_expiry_date,

        -- number of mass invoicing events (~24th of each month) between now and the next batch expiry date
        months_between(
            next_batch_expiry_date,
            date_from_parts(year(current_date()), month(current_date()), iff(day(current_date()) < 24, 1, {{ expiry_cutoff_day }} + 1))
        )::int
        - 1 as months_until_next_batch_expiry,

        -- estimate future spending (number of months * last month's usage), but don't allow negative months
        coalesce(c.last_month_credit_consumption, 0) * greatest(0, months_until_next_batch_expiry) as estimated_future_spending

    from near_term_expiry_events as e
        left join org_last_month_credit_consumption as c
            on e.organization_id = c.organization_id
),

prepaid_invoices as (
    -- all prepaid invoices
    select
        p.organization_id,
        p.prepaid_billing_client_contract_id,
        p.invoice_id,
        y.order_form_year_end_date,
        i.status,
        i.issued_at,
        i.due_date,
        i.amount_usd,

        -- custom definitions
        i.due_date <= current_date() as is_due,
        t.fee_balance_transaction_id is not null as is_paid -- DBCs granted for payment of invoice

    from {{ ref('int_prepaid_billing_invoices') }} as p
        left join {{ ref('rpt_prepaid_billing_invoices_year_dates') }} as y
            on p.invoice_id = y.invoice_id
        inner join invoices as i
            on p.invoice_id = i.invoice_id
        left join fee_balance_transactions as t
            on
                p.invoice_id = t.invoice_id
                and t.canceled_at is null
    where i.status not in ('cancelled', 'refunded', 'credited')
),

prepaid_invoices_summary as (
    -- Past payment compliance on prepaid invoices, and future-due invoices
    select
        organization_id,
        order_form_year_end_date + interval '1 day' as dbc_expiry_date,
        sum(amount_usd) as total_amount_usd,
        sum(case when is_due = true then amount_usd else 0 end) as due_amount_usd,
        sum(case when is_due = true and is_paid = false then amount_usd else 0 end) as unpaid_due_amount_usd,
        div0(due_amount_usd - unpaid_due_amount_usd, due_amount_usd) as pct_paid_due,
        sum(case when is_due = false then amount_usd else 0 end) as not_due_amount_usd,
        sum(case when is_due = false and is_paid = false then amount_usd else 0 end) as unpaid_not_due_amount_usd,
        unpaid_due_amount_usd + unpaid_not_due_amount_usd as total_to_be_paid_amount
    from prepaid_invoices
    group by all
),

pbc_balance_today as (
    select
        organization_id,
        sum(amount) as pbc_balance_today
    from fee_balance_transactions
    where
        canceled_at is null
        and type in {{ pbc_transaction_types }}
    group by all
),

final as (
    -- Final expiry forecast calculations
    select
        e.*,

        -- pbc balance today
        t.pbc_balance_today,

        -- prepaid invoices summary
        s.pct_paid_due as pct_paid_due,
        s.total_to_be_paid_amount as total_future_due_prepaid_invoices,
        coalesce(iff(s.pct_paid_due >= 0.75, total_future_due_prepaid_invoices, 0), 0) as estimated_future_grants,

        greatest(0, t.pbc_balance_today + estimated_future_grants - e.estimated_future_spending) as forecasted_balance_on_expiry_date,
        case
            when e.has_no_contracts_remaining = true then forecasted_balance_on_expiry_date
            else least(e.dbc_expiry_amount, forecasted_balance_on_expiry_date)
        end as expiry_amount_capped_by_forecasted_balance,

        -- final forecast: base forecast - all prior forecasted expiry amounts (this assumes we have already expired these credits from their balance)
        greatest(
            0,
            expiry_amount_capped_by_forecasted_balance
            - coalesce(
                sum(expiry_amount_capped_by_forecasted_balance)
                    over (partition by e.organization_id order by e.dbc_expiry_date rows between unbounded preceding and 1 preceding),
                0
            )
        ) as forecasted_expiry_amount

    from future_spending_estimate as e
        left join pbc_balance_today as t
            on e.organization_id = t.organization_id
        left join prepaid_invoices_summary as s
            on
                e.organization_id = s.organization_id
                and e.dbc_expiry_date = s.dbc_expiry_date
)

select * from final
