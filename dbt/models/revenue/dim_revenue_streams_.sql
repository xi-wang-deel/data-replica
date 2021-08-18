{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue_dimensions"]
) }}

select 'advanceFee' as revenue_stream, 'Fintech advance' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'deelCardsDeliveryFee' as revenue_stream, 'Fintech cards' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'deelCardsInterchange' as revenue_stream, 'Fintech cards' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'deelCardsNewCardFee' as revenue_stream, 'Fintech cards' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'dlocal' as revenue_stream, 'Fintech withdrawal' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'dpaAgreement' as revenue_stream, 'DPA Agreement' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'earlyPayout' as revenue_stream, 'Fintech advance' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'eorRevenues' as revenue_stream, 'EOR' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'eorRevenuesGrid' as revenue_stream, 'EOR' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'equipment' as revenue_stream, 'Equipment' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'fxAdvanceFee' as revenue_stream, 'Fintech advance' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'fxDeelCards' as revenue_stream, 'Fintech cards' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'fxDeelCardSpend' as revenue_stream, 'Fintech cards' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'fxDeelCrypto' as revenue_stream, 'Fintech withdrawal' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'fxPayinSpread' as revenue_stream, 'Fintech invoice' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'fxPayoutSpread' as revenue_stream, 'Fintech withdrawal' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'payinProviderFixed' as revenue_stream, 'Fintech invoice' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'payinProviderVariable' as revenue_stream, 'Fintech invoice' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'paymentFees' as revenue_stream, 'Fintech invoice' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'payoneer' as revenue_stream, 'Fintech withdrawal' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'payoneerBankTransfer' as revenue_stream, 'Fintech withdrawal' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'payoutExchangeFixed' as revenue_stream, 'Fintech withdrawal' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'payoutExchangeVariable' as revenue_stream, 'Fintech withdrawal' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'payoutProviderFixed' as revenue_stream, 'Fintech withdrawal' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'payoutProviderVariable' as revenue_stream, 'Fintech withdrawal' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'paypal' as revenue_stream, 'Fintech withdrawal' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'saasFees' as revenue_stream, 'SaaS fees' as revenue_category, true as active, true as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'serviceFees' as revenue_stream, 'Service fees' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'transferwiseFee' as revenue_stream, 'Fintech withdrawal' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to union all
select 'transferwiseRevenue' as revenue_stream, 'Fintech withdrawal' as revenue_category, true as active, false as migrated, '2000-01-01' as valid_from, '2999-12-31' valid_to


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
       'select '''||type||''' as revenue_stream, '''||cat||''' as revenue_category, true as active, false as migrated, ''2000-01-01'' as valid_from, ''2999-12-31'' valid_to union all'
from main_q
order by 2
 */