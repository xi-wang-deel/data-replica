{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["fact_revenues", "revenue"]
) }}

WITH revenue_union AS (
    SELECT transaction_id, null as invoice_id, revenue_stream_id, user_id, null as team_id, created_at::date as revenue_date, currency, amount, amount_usd as revenue_in_usd
    FROM {{ref('advance_fee')}}
    UNION ALL
    SELECT transaction_id, null as invoice_id, revenue_stream_id, user_id, null as team_id, created_at::date, currency, amount, amount_usd as revenue_in_usd
    FROM {{ref('deel_cards_delivery_fee')}}
    UNION ALL
    SELECT transaction_id, null as invoice_id, revenue_stream_id, user_id, null as team_id, created_at::date, currency, amount_usd, amount_usd as revenue_in_usd
    FROM {{ref('deel_cards_interchange')}}
    UNION ALL
    SELECT transaction_id, null as invoice_id, revenue_stream_id, user_id, null as team_id, created_at::date, currency, amount, amount_usd as revenue_in_usd
    FROM {{ref('deel_cards_new_card_fee')}}
    UNION ALL
    SELECT transaction_id, null as invoice_id, revenue_stream_id, user_id, null as team_id, created_at::date, currency, amount, amount_usd as revenue_in_usd
    FROM {{ref('dlocal')}}
    UNION ALL
    SELECT transaction_id, invoice_id, revenue_stream_id, user_id, team_id, created_at::date, currency, amount_usd, amount_usd as revenue_in_usd
    FROM {{ref('dpa_agreement')}}
    UNION ALL
    SELECT transaction_id, invoice_id, revenue_stream_id, user_id, null as team_id, created_at::date, currency, amount, amount_usd as revenue_in_usd
    FROM {{ref('early_pay_out')}}
    UNION ALL
    SELECT transaction_id, null as invoice_id, revenue_stream_id, user_id, team_id, created_at::date, currency, amount_usd, amount_usd as revenue_in_usd
    FROM {{ref('eor_revenues')}}
    UNION ALL
    SELECT transaction_id, null as invoice_id, revenue_stream_id, user_id, team_id, created_at::date, currency, amount_usd, amount_usd as revenue_in_usd
    FROM {{ref('eor_revenues_grid')}}
    UNION ALL
    SELECT transaction_id, invoice_id, revenue_stream_id, user_id, team_id, created_at::date, currency, amount, amount_usd as revenue_in_usd
    FROM {{ref('equipment')}}
    UNION ALL
    SELECT transaction_id, null as invoice_id, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd as revenue_in_usd
    FROM {{ref('fx_advance_fee')}}
    UNION ALL
    SELECT transaction_id, null as invoice_id, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    FROM {{ref('fx_deel_cards')}}
    UNION ALL
    SELECT transaction_id, null as invoice_id, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    FROM {{ref('fx_deel_card_spend')}}
    UNION ALL
    SELECT transaction_id, null as invoice_id, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    FROM {{ref('fx_deel_crypto')}}
    UNION ALL
    SELECT transaction_id, invoice_id, revenue_stream_id, user_id, team_id, paid_at::date, currency, amount, amount_usd
    FROM {{ref('fx_pay_in_spread')}}
    UNION ALL
    SELECT transaction_id, null, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    FROM {{ref('fx_pay_out_spread')}}
    UNION ALL
    SELECT transaction_id, null, revenue_stream_id, user_id, team_id, paid_at::date, currency, amount, amount_usd
    FROM {{ref('pay_in_provider_fixed')}}
    UNION ALL
    SELECT transaction_id, null, revenue_stream_id, user_id, team_id, paid_at::date, currency, amount, amount_usd
    FROM {{ref('pay_in_provider_variable')}}
    UNION ALL
    SELECT transaction_id, null, revenue_stream_id, user_id, team_id, paid_at::date, currency, amount, amount_usd
    FROM {{ref('payment_fees')}}
    UNION ALL
    SELECT transaction_id, null, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    FROM {{ref('pay_out_exchange_fixed')}}
    UNION ALL
    SELECT transaction_id, null, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    FROM {{ref('pay_out_exchange_variable')}}
    UNION ALL
    SELECT transaction_id, null, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    FROM {{ref('pay_out_provider_fixed')}}
    UNION ALL
    SELECT transaction_id, null, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    FROM {{ref('pay_out_provider_variable')}}
   UNION ALL
    SELECT transaction_id, null, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    FROM {{ref('payoneer')}}
    UNION ALL
    SELECT transaction_id, null, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    FROM {{ref('payoneer_bank_transfer')}}
    UNION ALL
    SELECT transaction_id, null, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    FROM {{ref('paypal')}}
    UNION ALL
    SELECT transaction_id, invoice_id,
           case
               when te.name like '%Deel Shield%' or te.is_deel_shield = true then 5
               else revenue_stream_id
           end revenue_stream_id,
           user_id, team_id, paid_at::date as paid_at, currency, amount as revenue, amount_usd
    FROM {{ref('saas_fees')}} sf
    LEFT JOIN {{ref('public_teams')}} te on te.id = sf.team_id
    UNION ALL
    SELECT transaction_id, invoice_id,
           case
               when te.name like '%Deel Shield%' or te.is_deel_shield = true then 5
               else revenue_stream_id
           end revenue_stream_id,
           user_id, team_id, paid_at::date as paid_at, currency, deel_fee as revenue, amount_usd
    FROM {{ref('service_fees')}} sf
    LEFT JOIN {{ref('public_teams')}} te on te.id = sf.team_id
    UNION ALL
    SELECT transaction_id, null, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    FROM {{ref('transferwise_fee')}}
    UNION ALL
    SELECT transaction_id, null, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    FROM {{ref('transferwise_revenue')}}
)
SELECT ru.transaction_id,
       ru.invoice_id,
       ru.revenue_stream_id,
       ru.user_id,
       coalesce(ru.team_id, tp.team_id, c.team_id, ci.team_id, itid.team_id) team_id,
       case when rs.revenue_type = 'Company' then te.organization_id else null end organization_id,
       ru.revenue_date,
       ru.revenue_in_usd
FROM revenue_union ru
join {{ref('dim_revenue_stream')}} rs on rs.revenue_stream_id = ru.revenue_stream_id
left join (select profile_id, max(team_id) as team_id from {{ref('public_team_profiles')}} group by 1) tp on ru.user_id = tp.profile_id
left join (select contractor_id, max(team_id) as team_id from {{ref('public_contracts')}} group by 1) c on ru.user_id = c.contractor_id
left join (select client_id, max(team_id) as team_id from {{ref('public_contracts')}} group by 1) ci on ru.user_id = ci.client_id
left join (select
        t.id, i.team_id
        from {{ref('public_transactions')}}  t
        join {{ref('public_invoices')}}  i on t.item_id_int = i.id
        where t.item_id_int is not null ) itid on itid.id = ru.transaction_id
left join {{ref('public_teams')}} te on te.id = coalesce(ru.team_id, tp.team_id, c.team_id, ci.team_id, itid.team_id)
WHERE ru.revenue_date <= current_date()

