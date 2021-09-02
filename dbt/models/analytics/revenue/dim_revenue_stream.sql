{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["revenue_dimensions"]
)}}

with main_data as (
    select 'advanceFee' as revenue_stream, 'Fintech advance' as revenue_category, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'deelCardsDeliveryFee' as revenue_stream, 'Fintech cards' as revenue_category, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'deelCardsInterchange' as revenue_stream, 'Fintech cards' as revenue_category, 1 as active, 0 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'deelCardsNewCardFee' as revenue_stream, 'Fintech cards' as revenue_category, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'deelShield' as revenue_stream, 'Deel shield' as revenue_category, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'dlocal' as revenue_stream, 'Fintech withdrawal' as revenue_category, 0 as active, 1 as migrated, '2000-01-01' as valid_from, '2021-04-06 10:33:14' valid_to union all
    select 'dpaAgreement' as revenue_stream, 'DPA Agreement' as revenue_category, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'earlyPayout' as revenue_stream, 'Fintech advance' as revenue_category, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'eorRevenues' as revenue_stream, 'EOR' as revenue_category, 1 as active, 0 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'eorRevenuesGrid' as revenue_stream, 'EOR' as revenue_category, 1 as active, 0 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'equipment' as revenue_stream, 'Equipment' as revenue_category, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'fxAdvanceFee' as revenue_stream, 'Fintech advance' as revenue_category, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'fxDeelCards' as revenue_stream, 'Fintech cards' as revenue_category, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'fxDeelCardSpend' as revenue_stream, 'Fintech cards' as revenue_category, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'fxDeelCrypto' as revenue_stream, 'Fintech withdrawal' as revenue_category, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'fxPayinSpread' as revenue_stream, 'Fintech invoice' as revenue_category, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'fxPayoutSpread' as revenue_stream, 'Fintech withdrawal' as revenue_category, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'payinProviderFixed' as revenue_stream, 'Fintech invoice' as revenue_category, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'payinProviderVariable' as revenue_stream, 'Fintech invoice' as revenue_category, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'paymentFees' as revenue_stream, 'Fintech invoice' as revenue_category, 0 as active, 1 as migrated, '2000-01-01' as valid_from, '2021-04-29 11:38:43' valid_to union all
    select 'payoneer' as revenue_stream, 'Fintech withdrawal' as revenue_category, 0 as active, 1 as migrated, '2000-01-01' as valid_from, '2021-04-22 10:31:25' valid_to union all
    select 'payoneerBankTransfer' as revenue_stream, 'Fintech withdrawal' as revenue_category, 0 as active, 1 as migrated, '2000-01-01' as valid_from, '2021-04-20 22:18:18' valid_to union all
    select 'payoutExchangeFixed' as revenue_stream, 'Fintech withdrawal' as revenue_category, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'payoutExchangeVariable' as revenue_stream, 'Fintech withdrawal' as revenue_category, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'payoutProviderFixed' as revenue_stream, 'Fintech withdrawal' as revenue_category, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'payoutProviderVariable' as revenue_stream, 'Fintech withdrawal' as revenue_category, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'paypal' as revenue_stream, 'Fintech withdrawal' as revenue_category, 0 as active, 1 as migrated, '2000-01-01' as valid_from, '2021-04-22 07:35:44' valid_to union all
    select 'saasFees' as revenue_stream, 'SaaS fees' as revenue_category, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'serviceFees' as revenue_stream, 'Service fees' as revenue_category, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
    select 'transferwiseFee' as revenue_stream, 'Fintech withdrawal' as revenue_category, 0 as active, 1 as migrated, '2000-01-01' as valid_from, '2021-04-30 08:16:10' valid_to union all
    select 'transferwiseRevenue' as revenue_stream, 'Fintech withdrawal' as revenue_category, 0 as active, 1 as migrated, '2000-01-01' as valid_from, '2021-04-30 08:15:33' valid_to union all
    select 'sorted' as revenue_stream, 'Zeitgold' as revenue_category, 1 as active, 1 as migrated, '2021-08-01' as valid_from, '2999-12-31' valid_to union all
    select 'subrental' as revenue_stream, 'Zeitgold' as revenue_category, 1 as active, 1 as migrated, '2000-08-01' as valid_from, '2999-12-31' valid_to
), rev_stats_history as (
    select revenue_stream,
        sum(case when date_part('day', revenue_date) <= date_part('day', CURRENT_TIMESTAMP)-1 then revenue_in_usd else 0 end) collected_mtd_last_3_months,
        sum(revenue_in_usd) collected_total_last_3_months
    from {{ref('fact_revenues')}}
    where to_char(revenue_date, 'YYYY-MM') in (to_char(CURRENT_TIMESTAMP - interval '1 month', 'YYYY-MM'), to_char(CURRENT_TIMESTAMP - interval '2 month', 'YYYY-MM'), to_char(CURRENT_TIMESTAMP - interval '3 month', 'YYYY-MM'))
    group by 1
    order by 1
), rev_stats_this_month as (
    select revenue_stream,
        round(sum(revenue_in_usd)) revenue_mtd_this_month
    from {{ref('fact_revenues')}}
    where to_char(revenue_date, 'YYYY-MM') in (to_char(CURRENT_TIMESTAMP, 'YYYY-MM'))
        and date_part('day', revenue_date) <= date_part('day', CURRENT_TIMESTAMP)-1
    group by 1
    order by 1
), rev_target as (
    select revenue_stream, month, target
    from {{ref('revenue_forecasts')}}
)
select md.revenue_stream, md.revenue_category, md.active, md.migrated, md.valid_from, md.valid_to,
       rd.revenue_mtd_this_month,
       round(rd.revenue_mtd_this_month / (rs.collected_mtd_last_3_months / rs.collected_total_last_3_months)) eom_projection,
       rt.target
from main_data md
left join rev_stats_history rs on rs.revenue_stream = md.revenue_stream
left join rev_stats_this_month rd on rd.revenue_stream = md.revenue_stream
left join rev_target rt on rt.revenue_stream = md.revenue_stream and rt.month = to_char(CURRENT_TIMESTAMP, 'YYYY-MM')

/*
QUERY TO GENERATE INSERTS
with main_q as (select
    case
        when type in ('saasFees') then 'SaaS fees'
        when type in ('serviceFees') then 'Service fees'
        when type in ('dlocal', 'fxDeelCrypto', 'fxPayoutSpread', 'payoneer', 'payoneerBankTransfer',
                      'payoutExchangeFixed', 'payoutExchangeVariable', 'payoutProviderFixed', 'payoutProviderVariable',
                      'paypal', 'transferwiseFee', 'transferwiseRevenue')
            then 'Fintech withdrawal'
        when type in ('fxPayinSpread', 'payinProviderFixed', 'payinProviderVariable', 'paymentFees') then 'Fintech invoice'
        when type in ('deelCardsDeliveryFee', 'deelCardsInterchange', 'deelCardsNewCardFee', 'fxDeelCards', 'fxDeelCardSpend') then 'Fintech cards'
        when type in ('advanceFee', 'fxAdvanceFee', 'earlyPayout') then 'Fintech advance'
        when type in ('eorRevenues', 'eorRevenuesGrid') then 'EOR'
        when type in ('dpaAgreement') then 'DPA Agreement'
        when type in ('equipment') then 'Equipment'
    end cat, type, count(1) cnt, max("createdAt") last_c
from revenues_rds."Revenues"
where "deletedAt" is null
group by 1,2
order by 2)

select cat, type, cnt, last_c,
       'select '''||type||''' as revenue_stream, '''||cat||''' as revenue_category, 1 as active, 0 as migrated, ''2000-01-01'' as valid_from, ''2999-12-31'' valid_to union all'
from main_q
order by 2
 */