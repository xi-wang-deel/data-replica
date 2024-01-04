-- fact_transactions.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

final as (
    select
        -- IDs
        tr.transaction_id,
        tr.profile_id,
        tr.contract_id,
        tr.invoice_id,
        tr.advance_id,
        tr.item_id,
        tr.deel_card_tx_id as card_transaction_id,
        tr.repayment_id,
        tr.team_id,

        -- Strings
        tr.transaction_type,
        coalesce(i.payment_method, wi.used_psp, wm.payment_method) as used_psp,
        tr.currency as transaction_currency,
        coalesce(c.country, wi.payload['address']['country'], t.country, o.legal_entity_country_code, p.country, 'Unknown') as transaction_country,

        -- Numerics
        abs(tr.amount) as amount_local_currency,
        iff(tr.currency in ('USD', 'USDC'), 1, coalesce(i.currency_rates['rates'][tr.currency], wi.rates['rates'][tr.currency], fx.fx_rate)::numeric(38,8)) as currency_fx_rate, -- apply conversion directly here
        abs(tr.amount) / currency_fx_rate as amount_usd,

        -- Booleans
        tr.pending,

        -- Dates

        -- Timestamps
        tr.completed_at,
        tr.created_at,
        tr.updated_at

        -- Semi-structured data
    from
        {{ ref('int_transactions') }} as tr
        left join {{ ref('base_invoices') }} as i
            on i.invoice_id = tr.invoice_id
        left join {{ ref('stg_deel_public__withdrawal') }} as wi
            on wi.transaction_id = tr.transaction_id
        left join {{ ref('stg_deel_public__withdraw_method') }} as wm
            on wm.withdraw_method_id = wi.transaction_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on c.contract_id = tr.contract_id
        left join conversion as fx
            on tr.currency = fx.to_currency
            and tr.created_at::date = fx.conversion_date
        left join {{ ref('base_team') }} as t
            on t.team_id = tr.team_id
        left join {{ ref('dim_organization') }} as o
            on o.organization_id = t.organization_id
        left join {{ ref('stg_deel_public__profile') }} as p
            on p.profile_id = tr.profile_id
    where {{ filter_out_test_data(profile_id_field = 'tr.profile_id',
                                contract_id_field = 'tr.contract_id',
                                team_id_field = 'tr.team_id') }}
)

select *
from final
