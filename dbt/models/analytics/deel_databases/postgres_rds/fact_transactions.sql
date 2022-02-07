{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["transform"]
)}}

select
    t.transaction_id,
    t.profile_id,
    t.contract_id,
    t.invoice_id,
    t.advance_id,
    t.item_id,
    t.deel_card_tx_id as card_transaction_id,
    t.repayment_id,
    t.transaction_type,
    t.pending,
    t.team_id,
    t.created_at,
    t.updated_at,
    t.completed_at,
    abs(t.amount) as amount_local_currency,
    t.currency as transaction_currency,
    (coalesce(i.currency_rates['rates'][t.currency]::numeric(38,8), wi.rates['rates'][t.currency], 1)::numeric(38,8)) as currency_fx_rate,
    (abs(t.amount)) / (coalesce(i.currency_rates['rates'][t.currency]::numeric(38,8), wi.rates['rates'][t.currency], 1)::numeric(38,8)) as amount_usd,
    coalesce(c.country, wi.payload['address']['country']) as transaction_country,
    coalesce(i.payment_method, wi.used_psp, wm.payment_method) as used_psp
from
     {{ active_snapshot('transactions_snapshot') }} as t
    left join {{ active_snapshot('invoices_snapshot') }} as i
        on i.transaction_id = t.transaction_id
    left join {{ active_snapshot('withdrawal_snapshot') }} as wi
        on wi.transaction_id = t.transaction_id
    left join {{ active_snapshot('withdraw_method_snapshot') }} as wm -- noqa: PRS
        on wm.withdraw_method_id = wi.transaction_id -- noqa: PRS
    left join {{ active_snapshot('contract_snapshot') }} as c -- noqa: PRS
        on c.contract_id = t.contract_id -- noqa: PRS