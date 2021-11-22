{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["revenue"]
)}}

select 1 as revenue_stream_id, 'advanceFee' as revenue_stream, 'Fintech advance' as revenue_category, 'Advance' as bod_revenue_category, 'Individual' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 2 as revenue_stream_id, 'deelCardsDeliveryFee' as revenue_stream, 'Fintech cards' as revenue_category, 'Cards' as bod_revenue_category, 'Individual' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 3 as revenue_stream_id, 'deelCardsInterchange' as revenue_stream, 'Fintech cards' as revenue_category, 'Cards' as bod_revenue_category, 'Individual' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 4 as revenue_stream_id, 'deelCardsNewCardFee' as revenue_stream, 'Fintech cards' as revenue_category, 'Cards' as bod_revenue_category, 'Individual' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 5 as revenue_stream_id, 'deelShield' as revenue_stream, 'Deel shield' as revenue_category, 'SaaS Contractor' as bod_revenue_category, 'Company' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 6 as revenue_stream_id, 'dlocal' as revenue_stream, 'Fintech withdrawal' as revenue_category, 'Payments' as bod_revenue_category, 'Individual' as revenue_type, 0 as active, 1 as migrated, '2000-01-01' as valid_from, '2021-04-06 10:33:14' valid_to union all
select 7 as revenue_stream_id, 'dpaAgreement' as revenue_stream, 'DPA Agreement' as revenue_category, 'SaaS Contractor' as bod_revenue_category, 'Company' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 8 as revenue_stream_id, 'earlyPayout' as revenue_stream, 'Fintech advance' as revenue_category, 'Advance' as bod_revenue_category, 'Individual' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 9 as revenue_stream_id, 'eorRevenues' as revenue_stream, 'EOR' as revenue_category, 'SaaS EOR' as bod_revenue_category, 'Company' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 10 as revenue_stream_id, 'eorRevenuesGrid' as revenue_stream, 'EOR' as revenue_category, 'SaaS EOR' as bod_revenue_category, 'Company' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 11 as revenue_stream_id, 'equipment' as revenue_stream, 'Equipment' as revenue_category, 'SaaS Contractor' as bod_revenue_category, 'Company' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 12 as revenue_stream_id, 'fxAdvanceFee' as revenue_stream, 'Fintech advance' as revenue_category, 'Advance' as bod_revenue_category, 'Individual' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 13 as revenue_stream_id, 'fxDeelCards' as revenue_stream, 'Fintech cards' as revenue_category, 'Cards' as bod_revenue_category, 'Individual' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 14 as revenue_stream_id, 'fxDeelCardSpend' as revenue_stream, 'Fintech cards' as revenue_category, 'Cards' as bod_revenue_category, 'Individual' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 15 as revenue_stream_id, 'fxDeelCrypto' as revenue_stream, 'Fintech withdrawal' as revenue_category, 'Payments' as bod_revenue_category, 'Individual' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 16 as revenue_stream_id, 'fxPayinSpread' as revenue_stream, 'Fintech invoice' as revenue_category, 'FX' as bod_revenue_category, 'Company' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 17 as revenue_stream_id, 'fxPayoutSpread' as revenue_stream, 'Fintech withdrawal' as revenue_category, 'Payments' as bod_revenue_category, 'Individual' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 18 as revenue_stream_id, 'payinProviderFixed' as revenue_stream, 'Fintech invoice' as revenue_category, 'FX' as bod_revenue_category, 'Company' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 19 as revenue_stream_id, 'payinProviderVariable' as revenue_stream, 'Fintech invoice' as revenue_category, 'FX' as bod_revenue_category, 'Company' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 20 as revenue_stream_id, 'paymentFees' as revenue_stream, 'Fintech invoice' as revenue_category, 'FX' as bod_revenue_category, 'Company' as revenue_type, 0 as active, 1 as migrated, '2000-01-01' as valid_from, '2021-04-29 11:38:43' valid_to union all
select 21 as revenue_stream_id, 'payoneer' as revenue_stream, 'Fintech withdrawal' as revenue_category, 'Payments' as bod_revenue_category, 'Individual' as revenue_type, 0 as active, 1 as migrated, '2000-01-01' as valid_from, '2021-04-22 10:31:25' valid_to union all
select 22 as revenue_stream_id, 'payoneerBankTransfer' as revenue_stream, 'Fintech withdrawal' as revenue_category, 'Payments' as bod_revenue_category, 'Individual' as revenue_type, 0 as active, 1 as migrated, '2000-01-01' as valid_from, '2021-04-20 22:18:18' valid_to union all
select 23 as revenue_stream_id, 'payoutExchangeFixed' as revenue_stream, 'Fintech withdrawal' as revenue_category, 'Payments' as bod_revenue_category, 'Individual' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 24 as revenue_stream_id, 'payoutExchangeVariable' as revenue_stream, 'Fintech withdrawal' as revenue_category, 'Payments' as bod_revenue_category, 'Individual' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 25 as revenue_stream_id, 'payoutProviderFixed' as revenue_stream, 'Fintech withdrawal' as revenue_category, 'Payments' as bod_revenue_category, 'Individual' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 26 as revenue_stream_id, 'payoutProviderVariable' as revenue_stream, 'Fintech withdrawal' as revenue_category, 'Payments' as bod_revenue_category, 'Individual' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 27 as revenue_stream_id, 'paypal' as revenue_stream, 'Fintech withdrawal' as revenue_category, 'Payments' as bod_revenue_category, 'Individual' as revenue_type, 0 as active, 1 as migrated, '2000-01-01' as valid_from, '2021-04-22 07:35:44' valid_to union all
select 28 as revenue_stream_id, 'saasFees' as revenue_stream, 'Contractor fees' as revenue_category, 'SaaS Contractor' as bod_revenue_category, 'Company' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 29 as revenue_stream_id, 'serviceFees' as revenue_stream, 'Contractor fees' as revenue_category, 'SaaS Contractor' as bod_revenue_category, 'Company' as revenue_type, 1 as active, 1 as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 30 as revenue_stream_id, 'transferwiseFee' as revenue_stream, 'Fintech withdrawal' as revenue_category, 'Payments' as bod_revenue_category, 'Individual' as revenue_type, 0 as active, 1 as migrated, '2000-01-01' as valid_from, '2021-04-30 08:16:10' valid_to union all
select 31 as revenue_stream_id, 'transferwiseRevenue' as revenue_stream, 'Fintech withdrawal' as revenue_category, 'Payments' as bod_revenue_category, 'Individual' as revenue_type, 0 as active, 1 as migrated, '2000-01-01' as valid_from, '2021-04-30 08:15:33' valid_to union all
select 32 as revenue_stream_id, 'sorted' as revenue_stream, 'Zeitgold' as revenue_category, 'Zeitgold' as bod_revenue_category, 'Company' as revenue_type, 1 as active, 0 as migrated, '2021-08-01' as valid_from, '2999-12-31' valid_to union all
select 33 as revenue_stream_id, 'subrental' as revenue_stream, 'Zeitgold' as revenue_category, 'Zeitgold' as bod_revenue_category, 'Company' as revenue_type, 1 as active, 0 as migrated, '2000-08-01' as valid_from, '2999-12-31' valid_to union all
select 34 as revenue_stream_id, 'deelPremium' as revenue_stream, 'Premium' as revenue_category, 'SaaS Contractor' as bod_revenue_category, 'Company' as revenue_type, 1 as active, 1 as migrated, '2021-10-01' as valid_from, '2999-12-31' valid_to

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