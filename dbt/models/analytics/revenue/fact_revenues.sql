{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["fact_revenues", "revenue"]
) }}

WITH revenue_union AS (
    select transaction_id, null as invoice_id, revenue_stream_id, user_id, null as team_id, created_at::date as revenue_date, currency, amount, amount_usd as revenue_in_usd
    from {{ref('advance_fee')}}
    union all
    select transaction_id, null as invoice_id, revenue_stream_id, user_id, null as team_id, created_at::date, currency, amount, amount_usd as revenue_in_usd
    from {{ref('deel_cards_delivery_fee')}}
    union all
    select transaction_id, null as invoice_id, revenue_stream_id, user_id, null as team_id, created_at::date, currency, amount_usd, amount_usd as revenue_in_usd
    from {{ref('deel_cards_interchange')}}
    union all
    select transaction_id, null as invoice_id, revenue_stream_id, user_id, null as team_id, created_at::date, currency, amount, amount_usd as revenue_in_usd
    from {{ref('deel_cards_new_card_fee')}}
    union all
    select transaction_id, null as invoice_id, revenue_stream_id, user_id, null as team_id, created_at::date, currency, amount, amount_usd as revenue_in_usd
    from {{ref('dlocal')}}
    union all
    select transaction_id, invoice_id, revenue_stream_id, user_id, team_id, created_at::date, currency, amount_usd, amount_usd as revenue_in_usd
    from {{ref('dpa_agreement')}}
    union all
    select transaction_id, invoice_id, revenue_stream_id, user_id, null as team_id, created_at::date, currency, amount, amount_usd as revenue_in_usd
    from {{ref('early_pay_out')}}
    union all
    select transaction_id, null as invoice_id, revenue_stream_id, user_id, team_id, created_at::date, currency, amount_usd, amount_usd as revenue_in_usd
    from {{ref('eor_revenues')}}
    union all
    select transaction_id, null as invoice_id, revenue_stream_id, user_id, team_id, created_at::date, currency, amount_usd, amount_usd as revenue_in_usd
    from {{ref('eor_revenues_grid')}}
    union all
    select transaction_id, invoice_id, revenue_stream_id, user_id, team_id, created_at::date, currency, amount, amount_usd as revenue_in_usd
    from {{ref('equipment')}}
    union all
    select transaction_id, null as invoice_id, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd as revenue_in_usd
    from {{ref('fx_advance_fee')}}
    union all
    select transaction_id, null as invoice_id, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    from {{ref('fx_deel_cards')}}
    union all
    select transaction_id, null as invoice_id, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    from {{ref('fx_deel_card_spend')}}
    union all
    select transaction_id, null as invoice_id, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    from {{ref('fx_deel_crypto')}}
    union all
    select transaction_id, invoice_id, revenue_stream_id, user_id, team_id, paid_at::date, currency, amount, amount_usd
    from {{ref('fx_pay_in_spread')}}
    union all
    select transaction_id, null, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    from {{ref('fx_pay_out_spread')}}
    union all
    select transaction_id, null, revenue_stream_id, user_id, team_id, paid_at::date, currency, amount, amount_usd
    from {{ref('pay_in_provider_fixed')}}
    union all
    select transaction_id, null, revenue_stream_id, user_id, team_id, paid_at::date, currency, amount, amount_usd
    from {{ref('pay_in_provider_variable')}}
    union all
    select transaction_id, null, revenue_stream_id, user_id, team_id, paid_at::date, currency, amount, amount_usd
    from {{ref('payment_fees')}}
    union all
    select transaction_id, null, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    from {{ref('pay_out_exchange_fixed')}}
    union all
    select transaction_id, null, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    from {{ref('pay_out_exchange_variable')}}
    union all
    select transaction_id, null, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    from {{ref('pay_out_provider_fixed')}}
    union all
    select transaction_id, null, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    from {{ref('pay_out_provider_variable')}}
   union all
    select transaction_id, null, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    from {{ref('payoneer')}}
    union all
    select transaction_id, null, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    from {{ref('payoneer_bank_transfer')}}
    union all
    select transaction_id, null, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    from {{ref('paypal')}}
    union all
    select transaction_id, invoice_id,
           case
               when te.name like '%Deel Shield%' or te.is_deel_shield = true then 5
               else revenue_stream_id
           end revenue_stream_id,
           user_id, team_id, paid_at::date as paid_at, currency, amount as revenue, amount_usd
    from {{ref('saas_fees')}} sf
    left join {{ref('public_teams')}} te on te.id = sf.team_id
    union all
    select transaction_id, invoice_id,
           case
               when te.name like '%Deel Shield%' or te.is_deel_shield = true then 5
               else revenue_stream_id
           end revenue_stream_id,
           user_id, team_id, paid_at::date as paid_at, currency, deel_fee as revenue, amount_usd
    from {{ref('service_fees')}} sf
    left join {{ref('public_teams')}} te on te.id = sf.team_id
    union all
    select transaction_id, null, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    from {{ref('transferwise_fee')}}
    union all
    select transaction_id, null, revenue_stream_id, user_id, null as team_id, paid_at::date, currency, amount, amount_usd
    from {{ref('transferwise_revenue')}}
), teams_input as (
    select distinct profile_id, team_id as team_id from {{ref('public_team_profiles')}} union all
    select distinct contractor_id, team_id as team_id from {{ref('public_contracts')}} union all
    select distinct client_id, team_id as team_id from {{ref('public_contracts')}}
), teams_info as (
    select profile_id, team_id, sum(count(distinct team_id)) over(partition by profile_id) cnt
    from teams_input
    where profile_id is not null and team_id is not null
    group by 1,2
)

select ru.transaction_id,
       ru.invoice_id,
       ru.revenue_stream_id,
       ru.user_id,
       ru.team_id,
       te.organization_id,
       ru.revenue_date,
       ru.revenue_in_usd
from
    revenue_union ru
    join {{ref('dim_revenue_stream')}} rs
        on rs.revenue_stream_id = ru.revenue_stream_id
    join {{ref('public_teams')}} te
        on te.id = ru.team_id
where
    ru.revenue_date <= current_date()
    and ru.team_id is not null
union all
select ru.transaction_id,
       ru.invoice_id,
       ru.revenue_stream_id,
       ru.user_id,
       coalesce(itid.team_id, ti.team_id) team_id,
       te.organization_id,
       ru.revenue_date,
       round(ru.revenue_in_usd / coalesce(greatest(ti.cnt, 1), 1),2) as revenue_in_usd
from
    revenue_union ru
    join {{ref('dim_revenue_stream')}} rs
        on rs.revenue_stream_id = ru.revenue_stream_id
    left join (select
        t.id, i.team_id
        from {{ref('public_transactions')}}  t
        join {{ref('public_invoices')}}  i on t.item_id_int = i.id
        where t.item_id_int is not null ) itid on itid.id = ru.transaction_id
    left join teams_info ti
        on ti.profile_id = ru.user_id -- TODO and ti.created_at < ru.revenue_date, take only teams existing before revenue https://letsdeel.atlassian.net/browse/CON-825
    left join {{ref('public_teams')}} te
        on te.id = coalesce(itid.team_id, ti.team_id)
where
    ru.revenue_date <= current_date()
    and ru.team_id is null