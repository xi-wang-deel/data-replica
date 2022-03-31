{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["revenue"]
) }}

select
 1 as revenue_stream_id,
 'advanceFee' as revenue_stream,
 'Fintech advance' as revenue_category,
 'Advance' as bod_revenue_category,
 'Individual' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 2 as revenue_stream_id,
 'deelCardsDeliveryFee' as revenue_stream,
 'Fintech cards' as revenue_category,
 'Cards' as bod_revenue_category,
 'Individual' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 3 as revenue_stream_id,
 'deelCardsInterchange' as revenue_stream,
 'Fintech cards' as revenue_category,
 'Cards' as bod_revenue_category,
 'Individual' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 4 as revenue_stream_id,
 'deelCardsNewCardFee' as revenue_stream,
 'Fintech cards' as revenue_category,
 'Cards' as bod_revenue_category,
 'Individual' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 5 as revenue_stream_id,
 'deelShield' as revenue_stream,
 'Deel shield' as revenue_category,
 'SaaS Contractor' as bod_revenue_category,
 'Company' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 6 as revenue_stream_id,
 'dlocal' as revenue_stream,
 'Fintech withdrawal' as revenue_category,
 'Payments' as bod_revenue_category,
 'Individual' as revenue_type,
 0 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2021-04-06 10:33:14' as valid_to
union all
select
 7 as revenue_stream_id,
 'dpaAgreement' as revenue_stream,
 'DPA Agreement' as revenue_category,
 'SaaS Contractor' as bod_revenue_category,
 'Company' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 8 as revenue_stream_id,
 'earlyPayout' as revenue_stream,
 'Fintech advance' as revenue_category,
 'Advance' as bod_revenue_category,
 'Individual' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 9 as revenue_stream_id,
 'eorRevenues' as revenue_stream,
 'EOR' as revenue_category,
 'SaaS EOR' as bod_revenue_category,
 'Company' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 10 as revenue_stream_id,
 'eorRevenuesGrid' as revenue_stream,
 'EOR' as revenue_category,
 'SaaS EOR' as bod_revenue_category,
 'Company' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 11 as revenue_stream_id,
 'equipment' as revenue_stream,
 'Equipment' as revenue_category,
 'SaaS Contractor' as bod_revenue_category,
 'Company' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 12 as revenue_stream_id,
 'fxAdvanceFee' as revenue_stream,
 'Fintech advance' as revenue_category,
 'Advance' as bod_revenue_category,
 'Individual' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 13 as revenue_stream_id,
 'fxDeelCards' as revenue_stream,
 'Fintech cards' as revenue_category,
 'Cards' as bod_revenue_category,
 'Individual' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 14 as revenue_stream_id,
 'fxDeelCardSpend' as revenue_stream,
 'Fintech cards' as revenue_category,
 'Cards' as bod_revenue_category,
 'Individual' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 15 as revenue_stream_id,
 'fxDeelCrypto' as revenue_stream,
 'Fintech withdrawal' as revenue_category,
 'Payments' as bod_revenue_category,
 'Individual' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 16 as revenue_stream_id,
 'fxPayinSpread' as revenue_stream,
 'Fintech invoice' as revenue_category,
 'FX' as bod_revenue_category,
 'Company' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 17 as revenue_stream_id,
 'fxPayoutSpread' as revenue_stream,
 'Fintech withdrawal' as revenue_category,
 'Payments' as bod_revenue_category,
 'Individual' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 18 as revenue_stream_id,
 'payinProviderFixed' as revenue_stream,
 'Fintech invoice' as revenue_category,
 'FX' as bod_revenue_category,
 'Company' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 19 as revenue_stream_id,
 'payinProviderVariable' as revenue_stream,
 'Fintech invoice' as revenue_category,
 'FX' as bod_revenue_category,
 'Company' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 20 as revenue_stream_id,
 'paymentFees' as revenue_stream,
 'Fintech invoice' as revenue_category,
 'FX' as bod_revenue_category,
 'Company' as revenue_type,
 0 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2021-04-29 11:38:43' as valid_to
union all
select
 21 as revenue_stream_id,
 'payoneer' as revenue_stream,
 'Fintech withdrawal' as revenue_category,
 'Payments' as bod_revenue_category,
 'Individual' as revenue_type,
 0 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2021-04-22 10:31:25' as valid_to
union all
select
 22 as revenue_stream_id,
 'payoneerBankTransfer' as revenue_stream,
 'Fintech withdrawal' as revenue_category,
 'Payments' as bod_revenue_category,
 'Individual' as revenue_type,
 0 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2021-04-20 22:18:18' as valid_to
union all
select
 23 as revenue_stream_id,
 'payoutExchangeFixed' as revenue_stream,
 'Fintech withdrawal' as revenue_category,
 'Payments' as bod_revenue_category,
 'Individual' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 24 as revenue_stream_id,
 'payoutExchangeVariable' as revenue_stream,
 'Fintech withdrawal' as revenue_category,
 'Payments' as bod_revenue_category,
 'Individual' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 25 as revenue_stream_id,
 'payoutProviderFixed' as revenue_stream,
 'Fintech withdrawal' as revenue_category,
 'Payments' as bod_revenue_category,
 'Individual' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 26 as revenue_stream_id,
 'payoutProviderVariable' as revenue_stream,
 'Fintech withdrawal' as revenue_category,
 'Payments' as bod_revenue_category,
 'Individual' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 27 as revenue_stream_id,
 'paypal' as revenue_stream,
 'Fintech withdrawal' as revenue_category,
 'Payments' as bod_revenue_category,
 'Individual' as revenue_type,
 0 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2021-04-22 07:35:44' as valid_to
union all
select
 28 as revenue_stream_id,
 'saasFees' as revenue_stream,
 'Contractor fees' as revenue_category,
 'SaaS Contractor' as bod_revenue_category,
 'Company' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 29 as revenue_stream_id,
 'serviceFees' as revenue_stream,
 'Contractor fees' as revenue_category,
 'SaaS Contractor' as bod_revenue_category,
 'Company' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 30 as revenue_stream_id,
 'transferwiseFee' as revenue_stream,
 'Fintech withdrawal' as revenue_category,
 'Payments' as bod_revenue_category,
 'Individual' as revenue_type,
 0 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2021-04-30 08:16:10' as valid_to
union all
select
 31 as revenue_stream_id,
 'transferwiseRevenue' as revenue_stream,
 'Fintech withdrawal' as revenue_category,
 'Payments' as bod_revenue_category,
 'Individual' as revenue_type,
 0 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2021-04-30 08:15:33' as valid_to
union all
select
 32 as revenue_stream_id,
 'sorted' as revenue_stream,
 'Zeitgold' as revenue_category,
 'Zeitgold' as bod_revenue_category,
 'Company' as revenue_type,
 1 as active,
 0 as migrated,
 '2021-08-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 33 as revenue_stream_id,
 'subrental' as revenue_stream,
 'Zeitgold' as revenue_category,
 'Zeitgold' as bod_revenue_category,
 'Company' as revenue_type,
 1 as active,
 0 as migrated,
 '2000-08-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 34 as revenue_stream_id,
 'deelPremium' as revenue_stream,
 'Premium' as revenue_category,
 'SaaS Contractor' as bod_revenue_category,
 'Company' as revenue_type,
 1 as active,
 1 as migrated,
 '2021-10-01' as valid_from,
 '2999-12-31' as valid_to
union all -- ONLY TEMPORARY IN MARCH 22 DR-2376
select
 35 as revenue_stream_id,
 'saasFeesExpected' as revenue_stream,
 'Contractor fees' as revenue_category,
 'SaaS Contractor' as bod_revenue_category,
 'Company' as revenue_type,
 1 as active,
 1 as migrated,
 '2000-01-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 36 as revenue_stream_id,
 'deelGlobalPayroll' as revenue_stream,
 'Global payroll' as revenue_category,
 'Global payroll' as bod_revenue_category,
 'Company' as revenue_type,
 1 as active,
 1 as migrated,
 '2021-10-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 37 as revenue_stream_id,
 'roots' as revenue_stream,
 'Roots' as revenue_category,
 'Roots' as bod_revenue_category,
 'Company' as revenue_type,
 1 as active,
 1 as migrated,
 '2021-10-01' as valid_from,
 '2999-12-31' as valid_to
union all
select
 38 as revenue_stream_id,
 'eorImmigrationServices' as revenue_stream,
 'EOR immigration fees' as revenue_category,
 'EOR immigration fees' as bod_revenue_category,
 'Company' as revenue_type,
 1 as active,
 1 as migrated,
 '2021-10-01' as valid_from,
 '2999-12-31' as valid_to