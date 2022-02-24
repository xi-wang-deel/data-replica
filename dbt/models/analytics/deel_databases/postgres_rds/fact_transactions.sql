{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["transform"]
) }}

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
    coalesce(c.country, wi.payload['address']['country'], ts.country, org.legal_entity_country_code, pr.country, 'Unknown') as transaction_country,
    coalesce(i.payment_method, wi.used_psp, wm.payment_method) as used_psp
from
     {{ active_snapshot('transactions_snapshot') }} as t
    left join {{ active_snapshot('invoices_snapshot') }} as i
        on i.invoice_id = t.invoice_id
    left join {{ active_snapshot('withdrawal_snapshot') }} as wi
        on wi.transaction_id = t.transaction_id
    left join {{ active_snapshot('withdraw_method_snapshot') }} as wm -- noqa: PRS
        on wm.withdraw_method_id = wi.transaction_id -- noqa: PRS
    left join {{ active_snapshot('contract_snapshot') }} as c -- noqa: PRS
        on c.contract_id = t.contract_id -- noqa: PRS
    left join {{ ref('dim_team') }} as ts -- noqa: PRS
        on ts.team_id = t.team_id
    left join {{ ref('dim_organization') }} as org -- noqa: PRS
        on org.organization_id = ts.organization_id
    left join {{ active_snapshot('profile_snapshot') }} as pr -- noqa: PRS
        on pr.profile_id = t.profile_id