{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

with interest_days as (
    select -1 + row_number() over (order by 0) i, start_date + i day
    from (select '2019-12-01'::date start_date, current_date() end_date)
             join table (generator(rowcount => 10000)) x
        qualify i < 1 + end_date - start_date
)


/*
with interest_days as (
                select
                    GENERATE_SERIES('2019-12-01', NOW(), '1 day'::interval) as day
                )
*/
select 'floatInterest' as revenue_stream, null as transaction_id, s.day as created_at, null as user_id, s.day as paid_at, 'USD' as currency,
  ((0.01891 * 2500000) / 365)::float as amount_usd, 'floatInterest' as version
from interest_days s
where s.day >= '2019-10-01' and s.day < '2020-05-26'
union all
select 'floatInterest' as revenue_stream, null as transaction_id, s.day as created_at, null as user_id, s.day as paid_at, 'USD' as currency,
  ((0.01 * 13200000) / 365)::float as amount_usd, 'floatInterest20200506' as version
from interest_days s
where s.day >= '2020-05-26' and s.day < '2020-09-08'
union all
select 'floatInterest' as revenue_stream, null as transaction_id, s.day as created_at, null as user_id, s.day as paid_at, 'USD' as currency,
  ((0.01 * 13200000) / 365)::float + ((0.0065 * 26800000) / 365)::float as amount_usd, 'floatInterest20200908' as version
from interest_days s
where s.day >= '2020-09-08' and s.day < '2020-12-09'
union all
select 'floatInterest' as revenue_stream, null as transaction_id, s.day as created_at, null as user_id, s.day as paid_at, 'USD' as currency,
  ((0.01 * 13200000) / 365)::float + ((0.0065 * 22800000) / 365)::float  as amount_usd, 'floatInterest20201210' as version
from interest_days s
where s.day >= '2020-12-09' and s.day < '9999-01-01'

/*
TEST: New VS OLD data: https://docs.google.com/spreadsheets/d/1VSyZBZ6AHQBI5OYT2RpkSY3G3CyV1RfNC1-aQYzf448/edit#gid=0
NEW:
    select to_char(PAID_AT, 'YYYY-MM'), sum(amount_usd)
    from analytics.dbt_revenue.fact_revenues
    where revenue_stream = 'saasFees'
    group by 1
    order by 1

OLD:
    select to_char(rev."transactionAt", 'YYYY-MM'), sum(amount)
    from revenues_rds."Revenues" rev
    where rev."deletedAt" is null and rev.type = 'saasFees'
    group by 1
    order by 1
 */