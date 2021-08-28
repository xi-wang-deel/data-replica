{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

with v1 as (
  select f.id internal_transaction_id, f.created_at, f.currency, f.card_id, f.payment_date as paid_at, f.description as type,
    f.amount::float amount
  from {{ref('cards_fees')}} f
  join {{ref('cards_cards')}} c on c.id = f.card_id
  join {{ref('cards_users')}} u on u.id = c.user_id
    where f.paid = true
    and u.service_id = 4
    and f.description IN ('delivery fee', 'Deel Inc. - Card Delivery Fee')
)

select 'deelCardsDeliveryFee' as revenue_stream, internal_transaction_id, created_at, paid_at, amount as amount_usd
from v1


/*
TEST: New VS OLD data:
https://docs.google.com/spreadsheets/d/1Ij_ihFfm_-Oyl2I00nHV-DrBBz37AtXlkJbSAS_mceM/edit#gid=1666443392
NEW:
    select to_char(created_at, 'YYYY-MM'), sum(amount_usd)
    from dev_transformation.dbt_revenue.deel_cards_delivery_fee
    group by 1
    order by 1

OLD:
    select to_char(rev."transactionAt", 'YYYY-MM'), sum(amount)
    from revenues_rds."Revenues" rev
    where rev."deletedAt" is null and rev.type = 'deelCardsDeliveryFee'
    group by 1
    order by 1

Test 2:
select table1.transaction_id, table1.amount_usd
from dev_transformation.dbt_revenue.fx_Deel_Cards table1
where table1.amount_usd not IN (0)
and table1.transaction_id NOT IN (SELECT table2.internaltransactionid FROM DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES table2)
order by 1
 */