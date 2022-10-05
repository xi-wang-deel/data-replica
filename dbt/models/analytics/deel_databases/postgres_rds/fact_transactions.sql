{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"]
) }}

-- noqa: disable=PRS

with conversion as (
    select
        fxt.conversion_date::date as conversion_date,
        fxt.to_currency,
        avg(fxt.rate) as rate
    from {{ ref('forex') }} fxt
    group by 1, 2
)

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
    -- apply conversion directly here
    iff(t.currency in ('USD', 'USDC'), 1, coalesce(i.currency_rates['rates'][t.currency], wi.rates['rates'][t.currency], fx.rate)::numeric(38,8)) as currency_fx_rate,
    abs(t.amount) / currency_fx_rate as amount_usd,
    coalesce(c.country, wi.payload['address']['country'], ts.country, org.legal_entity_country_code, pr.country, 'Unknown') as transaction_country,
    coalesce(i.payment_method, wi.used_psp, wm.payment_method) as used_psp
from
    {{ active_snapshot('transactions_snapshot') }} as t
    left join {{ ref('base_invoices') }} as i
        on i.invoice_id = t.invoice_id
    left join {{ active_snapshot('withdrawal_snapshot') }} as wi
        on wi.transaction_id = t.transaction_id
    left join {{ active_snapshot('withdraw_method_snapshot') }} as wm
        on wm.withdraw_method_id = wi.transaction_id
    left join {{ active_snapshot('contract_snapshot') }} as c
        on c.contract_id = t.contract_id
    left join {{ ref('dim_team') }} as ts
        on ts.team_id = t.team_id
    left join {{ ref('dim_organization') }} as org
        on org.organization_id = ts.organization_id
    left join {{ active_snapshot('profile_snapshot') }} as pr
        on pr.profile_id = t.profile_id
    left join conversion fx
        on t.currency = fx.to_currency
        and t.created_at::date = fx.conversion_date
where
    {{ filter_out_test_profile_id('t.profile_id') }} -- TODO: this should be only in one place before/after snapshot
    and {{ filter_out_test_contract_id('t.contract_id') }} -- TODO: this should be only in one place before/after snapshot
    and {{ filter_out_test_team_id('t.team_id') }} -- TODO: this should be only in one place before/after snapshot