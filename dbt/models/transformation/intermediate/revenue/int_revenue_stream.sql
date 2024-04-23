--int_revenue_stream.sql
{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

with base_stream_union as (
    select
        1 as revenue_stream_id,
        'advanceFee' as revenue_stream,
        'Fintech advance' as revenue_category,
        'Advance' as bod_revenue_category,
        'Individual' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Financial Services' as business_unit,
        'Payment Processing' as new_revenue_type,
        'Contractor Cash Advance' as new_revenue_stream

    union all

    select
        2 as revenue_stream_id,
        'deelCardsDeliveryFee' as revenue_stream,
        'Fintech cards' as revenue_category,
        'Card' as bod_revenue_category,
        'Individual' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Financial Services' as business_unit,
        'Services' as new_revenue_type,
        'Card Delivery' as new_revenue_stream

    union all

    select
        3 as revenue_stream_id,
        'deelCardsInterchange' as revenue_stream,
        'Fintech cards' as revenue_category,
        'Card' as bod_revenue_category,
        'Individual' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Financial Services' as business_unit,
        'Payment Processing' as new_revenue_type,
        'Card Interchange' as new_revenue_stream

    union all

    select
        4 as revenue_stream_id,
        'deelCardsNewCardFee' as revenue_stream,
        'Fintech cards' as revenue_category,
        'Card' as bod_revenue_category,
        'Individual' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Financial Services' as business_unit,
        'Services' as new_revenue_type,
        'New Card' as new_revenue_stream

    union all

    select
        5 as revenue_stream_id,
        'deelShield' as revenue_stream,
        'Deel shield' as revenue_category,
        'SaaS Contractor' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Contractor' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'Deel Shield Monthly Fee' as new_revenue_stream

    union all

    select
        6 as revenue_stream_id,
        'dlocal' as revenue_stream,
        'Fintech withdrawal' as revenue_category,
        'Payments' as bod_revenue_category,
        'Individual' as revenue_type,
        0 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2021-04-06 10:33:14' as valid_to,
        null as business_unit,
        null as new_revenue_type,
        null as new_revenue_stream

    union all

    select
        7 as revenue_stream_id,
        'dpaAgreement' as revenue_stream,
        'DPA Agreement' as revenue_category,
        'SaaS Contractor' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Incubation' as business_unit,
        'Services' as new_revenue_type,
        'DPA Agreement' as new_revenue_stream

    union all

    select
        8 as revenue_stream_id,
        'earlyPayout' as revenue_stream,
        'Fintech advance' as revenue_category,
        'Advance' as bod_revenue_category,
        'Individual' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Financial Services' as business_unit,
        'Payment Processing' as new_revenue_type,
        'Contractor Early Payout' as new_revenue_stream

    union all

    select
        9 as revenue_stream_id,
        'eorRevenues' as revenue_stream,
        'EOR' as revenue_category,
        'SaaS EOR' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'EOR' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'EOR Monthly Fee' as new_revenue_stream

    union all

    select
        10 as revenue_stream_id,
        'eorBenefitsAdmin' as revenue_stream,
        'EOR' as revenue_category,
        'SaaS EOR' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'EOR' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'EOR Benefits Monthly Fee' as new_revenue_stream

    union all

    select
        11 as revenue_stream_id,
        'equipment' as revenue_stream,
        'Equipment' as revenue_category,
        'SaaS Contractor' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Incubation' as business_unit,
        'Services' as new_revenue_type,
        'Equipment Shift' as new_revenue_stream

    union all

    select
        12 as revenue_stream_id,
        'fxAdvanceFee' as revenue_stream,
        'Fintech advance' as revenue_category,
        'Advance' as bod_revenue_category,
        'Individual' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Financial Services' as business_unit,
        'FX' as new_revenue_type,
        'Contractor Cash Advance FX' as new_revenue_stream

    union all

    select
        13 as revenue_stream_id,
        'fxDeelCards' as revenue_stream,
        'Fintech cards' as revenue_category,
        'Card' as bod_revenue_category,
        'Individual' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Financial Services' as business_unit,
        'FX' as new_revenue_type,
        'Card Load FX' as new_revenue_stream

    union all

    select
        14 as revenue_stream_id,
        'fxDeelCardSpend' as revenue_stream,
        'Fintech cards' as revenue_category,
        'Card' as bod_revenue_category,
        'Individual' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Financial Services' as business_unit,
        'FX' as new_revenue_type,
        'Card Spend FX' as new_revenue_stream

    union all

    select
        15 as revenue_stream_id,
        'fxDeelCrypto' as revenue_stream,
        'Fintech withdrawal' as revenue_category,
        'Payments' as bod_revenue_category,
        'Individual' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        null as business_unit,
        null as new_revenue_type,
        null as new_revenue_stream

    union all

    select
        16 as revenue_stream_id,
        'fxPayinSpread' as revenue_stream,
        'Fintech invoice' as revenue_category,
        'FX' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Financial Services' as business_unit,
        'FX' as new_revenue_type,
        'Payin FX Spread' as new_revenue_stream


    union all

    select
        17 as revenue_stream_id,
        'fxPayoutSpread' as revenue_stream,
        'Fintech withdrawal' as revenue_category,
        'Payments' as bod_revenue_category,
        'Individual' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Financial Services' as business_unit,
        'FX' as new_revenue_type,
        'Payout FX Spread' as new_revenue_stream

    union all

    select
        18 as revenue_stream_id,
        'payinProviderFixed' as revenue_stream,
        'Fintech invoice' as revenue_category,
        'FX' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Financial Services' as business_unit,
        'Payment Processing' as new_revenue_type,
        'Payin Provider Fixed' as new_revenue_stream

    union all

    select
        19 as revenue_stream_id,
        'payinProviderVariable' as revenue_stream,
        'Fintech invoice' as revenue_category,
        'FX' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Financial Services' as business_unit,
        'Payment Processing' as new_revenue_type,
        'Payin Provider Variable' as new_revenue_stream

    union all

    select
        20 as revenue_stream_id,
        'paymentFees' as revenue_stream,
        'Fintech invoice' as revenue_category,
        'FX' as bod_revenue_category,
        'Company' as revenue_type,
        0 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2021-04-29 11:38:43' as valid_to,
        null as business_unit,
        null as new_revenue_type,
        null as new_revenue_stream

    union all

    select
        21 as revenue_stream_id,
        'payoneer' as revenue_stream,
        'Fintech withdrawal' as revenue_category,
        'Payments' as bod_revenue_category,
        'Individual' as revenue_type,
        0 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2021-04-22 10:31:25' as valid_to,
        null as business_unit,
        null as new_revenue_type,
        null as new_revenue_stream

    union all

    select
        22 as revenue_stream_id,
        'payoneerBankTransfer' as revenue_stream,
        'Fintech withdrawal' as revenue_category,
        'Payments' as bod_revenue_category,
        'Individual' as revenue_type,
        0 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2021-04-20 22:18:18' as valid_to,
        null as business_unit,
        null as new_revenue_type,
        null as new_revenue_stream

    union all

    select
        23 as revenue_stream_id,
        'payoutExchangeFixed' as revenue_stream,
        'Fintech withdrawal' as revenue_category,
        'Payments' as bod_revenue_category,
        'Individual' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Financial Services' as business_unit,
        'Payment Processing' as new_revenue_type,
        'Payout Provider FX Fixed' as new_revenue_stream

    union all

    select
        24 as revenue_stream_id,
        'payoutExchangeVariable' as revenue_stream,
        'Fintech withdrawal' as revenue_category,
        'Payments' as bod_revenue_category,
        'Individual' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Financial Services' as business_unit,
        'Payment Processing' as new_revenue_type,
        'Payout Provider FX Variable' as new_revenue_stream

    union all

    select
        25 as revenue_stream_id,
        'payoutProviderFixed' as revenue_stream,
        'Fintech withdrawal' as revenue_category,
        'Payments' as bod_revenue_category,
        'Individual' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Financial Services' as business_unit,
        'Payment Processing' as new_revenue_type,
        'Payout Provider Fixed' as new_revenue_stream

    union all

    select
        26 as revenue_stream_id,
        'payoutProviderVariable' as revenue_stream,
        'Fintech withdrawal' as revenue_category,
        'Payments' as bod_revenue_category,
        'Individual' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Financial Services' as business_unit,
        'Payment Processing' as new_revenue_type,
        'Payout Provider Variable' as new_revenue_stream

    union all

    select
        27 as revenue_stream_id,
        'paypal' as revenue_stream,
        'Fintech withdrawal' as revenue_category,
        'Payments' as bod_revenue_category,
        'Individual' as revenue_type,
        0 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2021-04-22 07:35:44' as valid_to,
        null as business_unit,
        null as new_revenue_type,
        null as new_revenue_stream

    union all

    select
        28 as revenue_stream_id,
        'saasFees' as revenue_stream,
        'Contractor fees' as revenue_category,
        'SaaS Contractor' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Contractor' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'Contractor Monthly Fee' as new_revenue_stream

    union all

    select
        29 as revenue_stream_id,
        'serviceFees' as revenue_stream,
        'Contractor fees' as revenue_category,
        'SaaS Contractor' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Contractor' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'Contractor Monthly Variable Fee' as new_revenue_stream

    union all

    select
        30 as revenue_stream_id,
        'transferwiseFee' as revenue_stream,
        'Fintech withdrawal' as revenue_category,
        'Payments' as bod_revenue_category,
        'Individual' as revenue_type,
        0 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2021-04-30 08:16:10' as valid_to,
        null as business_unit,
        null as new_revenue_type,
        null as new_revenue_stream

    union all

    select
        31 as revenue_stream_id,
        'transferwiseRevenue' as revenue_stream,
        'Fintech withdrawal' as revenue_category,
        'Payments' as bod_revenue_category,
        'Individual' as revenue_type,
        0 as active,
        true as is_mrr,
        true as is_arr,
        '2000-01-01' as valid_from,
        '2021-04-30 08:15:33' as valid_to,
        null as business_unit,
        null as new_revenue_type,
        null as new_revenue_stream

    union all

    select
        32 as revenue_stream_id,
        'sorted' as revenue_stream,
        'Zeitgold' as revenue_category,
        'Zeitgold' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2021-08-01' as valid_from,
        '2999-12-31' as valid_to,
        'Incubation' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'Zeitgold Sorted' as new_revenue_stream

    union all

    select
        33 as revenue_stream_id,
        'subrental' as revenue_stream,
        'Zeitgold' as revenue_category,
        'Zeitgold' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2000-08-01' as valid_from,
        '2999-12-31' as valid_to,
        'Incubation' as business_unit,
        'Other' as new_revenue_type,
        'Zeitgold Subrental' as new_revenue_stream

    union all

    select
        34 as revenue_stream_id,
        'deelPremium' as revenue_stream,
        'Premium' as revenue_category,
        'SaaS Contractor' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2021-10-01' as valid_from,
        '2999-12-31' as valid_to,
        'Contractor' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'Premium Monthly Fee' as new_revenue_stream

    union all

    select
        36 as revenue_stream_id,
        'platformFee' as revenue_stream,
        'Global payroll' as revenue_category,
        'Global Payroll' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'Global Payroll Monthly Fee' as new_revenue_stream

    union all

    select
        37 as revenue_stream_id,
        'deel_engage' as revenue_stream,
        'Deel Engage' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2021-10-01' as valid_from,
        '2999-12-31' as valid_to,
        'HRIS/People Software' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'Deel Engage' as new_revenue_stream

    union all

    select
        38 as revenue_stream_id,
        'eorImmigrationServices' as revenue_stream,
        'EOR immigration fees' as revenue_category,
        'SaaS EOR' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2021-10-01' as valid_from,
        '2999-12-31' as valid_to,
        'Mobility' as business_unit,
        'Services' as new_revenue_type,
        'EOR Mobility' as new_revenue_stream

    union all

    select
        39 as revenue_stream_id,
        'legalpadVisas' as revenue_stream,
        'Legalpad' as revenue_category,
        'Legalpad' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-08-01' as valid_from,
        '2999-12-31' as valid_to,
        'Mobility' as business_unit,
        'Services' as new_revenue_type,
        'Legalpad' as new_revenue_stream

    union all

    select
        40 as revenue_stream_id,
        'hofyMonthlyFee' as revenue_stream,
        'hofyEquipment' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-09-19' as valid_from,
        '2999-12-31' as valid_to,
        'Incubation' as business_unit,
        'Revenue Share' as new_revenue_type,
        'Hofy Equipment Monthly' as new_revenue_stream

    union all

    select
        41 as revenue_stream_id,
        'benefitsShare' as revenue_stream,
        'EOR' as revenue_category,
        'SaaS EOR' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-06-01' as valid_from,
        '2999-12-31' as valid_to,
        'EOR' as business_unit,
        'Revenue Share' as new_revenue_type,
        'EOR Benefits Revenue Share' as new_revenue_stream

    union all

    select
        42 as revenue_stream_id,
        'Equity Annual Fee' as revenue_stream,
        'Equity' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-06-01' as valid_from,
        '2999-12-31' as valid_to,
        'Incubation' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'Equity Annual Fee  ' as new_revenue_stream

    union all

    select
        43 as revenue_stream_id,
        'weworkAccess' as revenue_stream,
        'WeWork Access Fee' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-10-06' as valid_from,
        '2999-12-31' as valid_to,
        'Incubation' as business_unit,
        'Revenue Share' as new_revenue_type,
        'WeWork All Access' as new_revenue_stream

    union all

    select
        44 as revenue_stream_id,
        'backgroundChecks' as revenue_stream,
        'Background Checks Fee' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-10-06' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'Revenue Share' as new_revenue_type,
        'Background Checks' as new_revenue_stream

    union all

    select
        45 as revenue_stream_id,
        'onBoardingOffBoardingFee' as revenue_stream,
        'Global payroll' as revenue_category,
        'Global Payroll' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'Services' as new_revenue_type,
        'Payroll Onboarding Offboarding' as new_revenue_stream

    union all

    select
        46 as revenue_stream_id,
        'fundingFee' as revenue_stream,
        'Global payroll' as revenue_category,
        'Global Payroll' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-12-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'Payroll Funding' as new_revenue_stream

    union all

    select
        47 as revenue_stream_id,
        'partnershipRevShare' as revenue_stream,
        'Partnership Rev share' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-10-01' as valid_from,
        '2999-12-31' as valid_to,
        'Incubation' as business_unit,
        'Revenue Share' as new_revenue_type,
        'Partnership Revenue Share' as new_revenue_stream

    union all

    select
        48 as revenue_stream_id,
        'Global HR Consulting Monthly' as revenue_stream,
        'Global HR Consulting' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-10-01' as valid_from,
        '2999-12-31' as valid_to,
        'Incubation' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'Global HR Consulting Monthly Fee' as new_revenue_stream

    union all

    select
        49 as revenue_stream_id,
        'payoneerRevShare' as revenue_stream,
        'PSP Rev share' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-10-01' as valid_from,
        '2999-12-31' as valid_to,
        'Financial Services' as business_unit,
        'Payment Processing' as new_revenue_type,
        'Payoneer Payin Payout' as new_revenue_stream

    union all

    select
        50 as revenue_stream_id,
        'Payin' as revenue_stream,
        'Global payroll' as revenue_category,
        'Global Payroll' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'Payment Processing' as new_revenue_type,
        'Payroll Payin' as new_revenue_stream

    union all

    select
        51 as revenue_stream_id,
        'GP Implementation Fee' as revenue_stream,
        'Global payroll' as revenue_category,
        'Global Payroll' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-12-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'Services' as new_revenue_type,
        'Payroll Employee Contracts' as new_revenue_stream

    union all

    select
        52 as revenue_stream_id,
        'PYG - Payroll Monthly Fee' as revenue_stream,
        'PayGroup' as revenue_category,
        'PayGroup' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-11-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'PYG - Payroll Monthly Fee' as new_revenue_stream

    union all

    select
        53 as revenue_stream_id,
        'CapBase' as revenue_stream,
        'CapBase' as revenue_category,
        'CapBase' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2023-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Incubation' as business_unit,
        'Other' as new_revenue_type,
        'CapBase' as new_revenue_stream

    union all

    select
        54 as revenue_stream_id,
        'New reports and Modifications' as revenue_stream,
        'Global payroll' as revenue_category,
        'Global Payroll' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2023-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'Services' as new_revenue_type,
        'Payroll New Report and Modifications' as new_revenue_stream

    union all

    select
        55 as revenue_stream_id,
        'DPO' as revenue_stream,
        'DPO' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-11-01' as valid_from,
        '2999-12-31' as valid_to,
        'Incubation' as business_unit,
        'Services' as new_revenue_type,
        'DPO as a Service' as new_revenue_stream

    union all

    select
        56 as revenue_stream_id,
        'eorLocalcollectionfee' as revenue_stream,
        'EOR' as revenue_category,
        'SaaS EOR' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2023-03-01' as valid_from,
        '2999-12-31' as valid_to,
        'EOR' as business_unit,
        'Payment Processing' as new_revenue_type,
        'EOR Local Collection' as new_revenue_stream

    union all

    select
        57 as revenue_stream_id,
        'offBoardingFee' as revenue_stream,
        'EOR' as revenue_category,
        'SaaS EOR' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-11-01' as valid_from,
        '2999-12-31' as valid_to,
        'EOR' as business_unit,
        'Services' as new_revenue_type,
        'EOR Offboarding' as new_revenue_stream

    union all

    select
        58 as revenue_stream_id,
        'offcyclePayrollFee' as revenue_stream,
        'EOR' as revenue_category,
        'SaaS EOR' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2023-04-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'Services' as new_revenue_type,
        'Payroll Offcycle' as new_revenue_stream

    union all

    select
        59 as revenue_stream_id,
        'eorSetupFee' as revenue_stream,
        'EOR' as revenue_category,
        'Not SaaS EOR' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        false as is_mrr,
        false as is_arr,
        '2023-06-01' as valid_from,
        '2999-12-31' as valid_to,
        'EOR' as business_unit,
        'Other' as new_revenue_type,
        'EOR Setup Fee' as new_revenue_stream

    union all

    select
        60 as revenue_stream_id,
        'eorWetInkFee' as revenue_stream,
        'EOR' as revenue_category,
        'Not SaaS EOR' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        false as is_mrr,
        false as is_arr,
        '2023-07-01' as valid_from,
        '2999-12-31' as valid_to,
        'EOR' as business_unit,
        'Services' as new_revenue_type,
        'EOR Printed Agreement' as new_revenue_stream

    union all

    select
        61 as revenue_stream_id,
        'gpAccruals' as revenue_stream,
        'Global payroll' as revenue_category,
        'Global Payroll' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2023-06-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'Global Payroll Annual Fee Accruals' as new_revenue_stream

    union all

    select
        62 as revenue_stream_id,
        'foreign_currency_contract_fee' as revenue_stream,
        'EOR' as revenue_category,
        'Not SaaS EOR' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        false as is_mrr,
        false as is_arr,
        '2023-06-01' as valid_from,
        '2999-12-31' as valid_to,
        'EOR' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'EOR Foreign Currency Contract Monthly Fee' as new_revenue_stream

    union all

    select
        63 as revenue_stream_id,
        'us_payroll_platform_fee' as revenue_stream,
        'US Payroll' as revenue_category,
        'US Payroll' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2023-07-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'US Payroll Monthly Fee' as new_revenue_stream

    union all

    select
        64 as revenue_stream_id,
        'us_payroll_payroll_registration_setup_fee' as revenue_stream,
        'US Payroll' as revenue_category,
        'US Payroll' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        false as is_mrr,
        false as is_arr,
        '2023-07-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'Services' as new_revenue_type,
        'US Payroll Registration' as new_revenue_stream

    union all

    select
        65 as revenue_stream_id,
        'us_payroll_franchise_registration_setup_fee' as revenue_stream,
        'US Payroll' as revenue_category,
        'US Payroll' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        false as is_mrr,
        false as is_arr,
        '2023-06-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'Services' as new_revenue_type,
        'US Franchise Registration' as new_revenue_stream

    union all

    select
        66 as revenue_stream_id,
        'PaygroupAccruals' as revenue_stream,
        'PayGroup' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2023-06-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'Other' as new_revenue_type,
        'PayGroup Accruals' as new_revenue_stream

    union all

    select
        67 as revenue_stream_id,
        'TravelInsuranceMonthlyFee' as revenue_stream,
        'TravelInsurance' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2023-06-01' as valid_from,
        '2999-12-31' as valid_to,
        'Incubation' as business_unit,
        'Revenue Share' as new_revenue_type,
        'Travel Insurance Monthly' as new_revenue_stream

    union all

    select
        68 as revenue_stream_id,
        'CustomDomainFee' as revenue_stream,
        'CustomDomain' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2023-01-01' as valid_from,
        '2999-12-31' as valid_to,
        null as business_unit,
        null as new_revenue_type,
        null as new_revenue_stream

    union all

    select
        69 as revenue_stream_id,
        'hofyTerminationFee' as revenue_stream,
        'hofyEquipment' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        false as is_mrr,
        false as is_arr,
        '2023-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Incubation' as business_unit,
        'Revenue Share' as new_revenue_type,
        'Hofy Equipment Termination' as new_revenue_stream

    union all

    select
        70 as revenue_stream_id,
        'hofySemiannualMonthlyFee' as revenue_stream,
        'hofyEquipment' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2023-01-01' as valid_from,
        '2999-12-31' as valid_to,
        'Incubation' as business_unit,
        'Revenue Share' as new_revenue_type,
        'Hofy Equipment Semiannual' as new_revenue_stream

    union all

    select
        71 as revenue_stream_id,
        'TravelInsuranceAnnualMonthlyFee' as revenue_stream,
        'TravelInsurance' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2023-06-01' as valid_from,
        '2999-12-31' as valid_to,
        'Incubation' as business_unit,
        'Revenue Share' as new_revenue_type,
        'Travel Insurance Annual' as new_revenue_stream

    union all

    select
        72 as revenue_stream_id,
        'ImmigrationStandalone' as revenue_stream,
        'ImmigrationStandalone' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-08-01' as valid_from,
        '2999-12-31' as valid_to,
        'Mobility' as business_unit,
        'Other' as new_revenue_type,
        'Other Mobility Fees' as new_revenue_stream

    union all

    select
        73 as revenue_stream_id,
        'peo_fee' as revenue_stream,
        'PEO Revenues' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-08-01' as valid_from,
        '2999-12-31' as valid_to,
        'EOR' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'PEO Monthly Fee' as new_revenue_stream

    union all

    select
        74 as revenue_stream_id,
        'cash_pooling' as revenue_stream,
        'Cash Pooling' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2023-11-01' as valid_from,
        '2999-12-31' as valid_to,
        'Financial Services' as business_unit,
        'Client funds Interests' as new_revenue_type,
        'Cash Pooling' as new_revenue_stream

    union all

    select
        75 as revenue_stream_id,
        'eor_mass_termination_fee' as revenue_stream,
        'Not SaaS EOR' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        false as is_mrr,
        false as is_arr,
        '2023-11-01' as valid_from,
        '2999-12-31' as valid_to,
        'EOR' as business_unit,
        'Services' as new_revenue_type,
        'EOR Mass Termination Fee' as new_revenue_stream

    union all

    select
        76 as revenue_stream_id,
        'late_payment_fee' as revenue_stream,
        'Fintech invoice' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        false as is_mrr,
        false as is_arr,
        '2023-06-01' as valid_from,
        '2999-12-31' as valid_to,
        'Financial Services' as business_unit,
        'Other' as new_revenue_type,
        'Late Payment Fee' as new_revenue_stream

    union all

    select
        77 as revenue_stream_id,
        'payoutProviderCrossborder' as revenue_stream,
        'Fintech withdrawal' as revenue_category,
        'Payments' as bod_revenue_category,
        'Individual' as revenue_type,
        1 as active,
        false as is_mrr,
        false as is_arr,
        '2023-12-01' as valid_from,
        '2999-12-31' as valid_to,
        'Financial Services' as business_unit,
        'Payment Processing' as new_revenue_type,
        'Payout Provider Cross Border' as new_revenue_stream

    union all

    select
        78 as revenue_stream_id,
        'gpAddons' as revenue_stream,
        'Global payroll' as revenue_category,
        'Global Payroll' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2023-12-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'Services' as new_revenue_type,
        'Payroll Add-ons' as new_revenue_stream

    union all

    select
        79 as revenue_stream_id,
        'gpYearlyclosingfee' as revenue_stream,
        'Global payroll' as revenue_category,
        'Global Payroll' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2023-12-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'Services' as new_revenue_type,
        'Payroll Year End Closing' as new_revenue_stream

    union all

    select
        80 as revenue_stream_id,
        'Payroll Parallel Run Fee' as revenue_stream,
        'Global payroll' as revenue_category,
        'Global Payroll' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2023-12-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'Services' as new_revenue_type,
        'Payroll Parallel Run Fee' as new_revenue_stream

    union all

    select
        81 as revenue_stream_id,
        'Equity Implementation Fee' as revenue_stream,
        'Equity' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-10-01' as valid_from,
        '2999-12-31' as valid_to,
        'Incubation' as business_unit,
        'Services' as new_revenue_type,
        'Equity Implementation Fee' as new_revenue_stream

    union all

    select
        82 as revenue_stream_id,
        'Equity EOR By Employee Fee' as revenue_stream,
        'Equity' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-10-01' as valid_from,
        '2999-12-31' as valid_to,
        'Incubation' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'Equity EOR By Employee Fee' as new_revenue_stream

    union all

    select
        83 as revenue_stream_id,
        'Equity Maintenance Fee' as revenue_stream,
        'Equity' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-10-01' as valid_from,
        '2999-12-31' as valid_to,
        'Incubation' as business_unit,
        'Services' as new_revenue_type,
        'Equity Maintenance Fee' as new_revenue_stream

    union all

    select
        84 as revenue_stream_id,
        'Global HR Consulting Project Fee' as revenue_stream,
        'Global HR Consulting' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-10-01' as valid_from,
        '2999-12-31' as valid_to,
        'Incubation' as business_unit,
        'Services' as new_revenue_type,
        'Global HR Consulting Project Fee' as new_revenue_stream

    union all

    select
        85 as revenue_stream_id,
        'Global HR Consulting Annual' as revenue_stream,
        'Global HR Consulting' as revenue_category,
        'Other' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2022-10-01' as valid_from,
        '2999-12-31' as valid_to,
        'Incubation' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'Global HR Consulting Annual' as new_revenue_stream

    union all

    select
        86 as revenue_stream_id,
        'PYSP - Payroll Platform Subscription - Master' as revenue_stream,
        'PaySpace' as revenue_category,
        'PaySpace' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'PYSP - Payroll Platform Subscription - Master' as new_revenue_stream

    union all

    select
        87 as revenue_stream_id,
        'PYG - Astute' as revenue_stream,
        'PayGroup' as revenue_category,
        'PayGroup' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'PYG - Astute' as new_revenue_stream

    union all

    select
        88 as revenue_stream_id,
        'PYG - IWS Rostering & Payroll' as revenue_stream,
        'PayGroup' as revenue_category,
        'PayGroup' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'PYG - IWS Rostering & Payroll' as new_revenue_stream

    union all

    select
        89 as revenue_stream_id,
        'PYG - IWS Accounting' as revenue_stream,
        'PayGroup' as revenue_category,
        'PayGroup' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'PYG - IWS Accounting ' as new_revenue_stream

    union all

    select
        90 as revenue_stream_id,
        'PYG - EOR' as revenue_stream,
        'PayGroup' as revenue_category,
        'PayGroup' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'EOR' as business_unit,
        'Services' as new_revenue_type,
        'PYG - EOR' as new_revenue_stream

    union all

    select
        91 as revenue_stream_id,
        'PYG - COR' as revenue_stream,
        'PayGroup' as revenue_category,
        'PayGroup' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'Contractor' as business_unit,
        'Services' as new_revenue_type,
        'PYG - COR' as new_revenue_stream

    union all

    select
        92 as revenue_stream_id,
        'PYG - Funding Fee (GPP)' as revenue_stream,
        'PayGroup' as revenue_category,
        'PayGroup' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'Payment Processing' as new_revenue_type,
        'PYG - Funding Fee (GPP)' as new_revenue_stream

    union all

    select
        93 as revenue_stream_id,
        'PYG - Consulting Services' as revenue_stream,
        'PayGroup' as revenue_category,
        'PayGroup' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'Services' as new_revenue_type,
        'PYG - Consulting Services' as new_revenue_stream

    union all

    select
        94 as revenue_stream_id,
        'PYG - HRIS and TalentOZ' as revenue_stream,
        'PayGroup' as revenue_category,
        'PayGroup' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'HRIS/People Software' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'PYG - HRIS and TalentOZ' as new_revenue_stream

    union all

    select
        95 as revenue_stream_id,
        'PYG - Onboarding Fee' as revenue_stream,
        'PayGroup' as revenue_category,
        'PayGroup' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'Services' as new_revenue_type,
        'PYG - Onboarding Fee' as new_revenue_stream

    union all

    select
        96 as revenue_stream_id,
        'PYG - Payroll Lodgement' as revenue_stream,
        'PayGroup' as revenue_category,
        'PayGroup' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'PYG - Payroll Lodgement' as new_revenue_stream

    union all

    select
        97 as revenue_stream_id,
        'PYG - Flare' as revenue_stream,
        'PayGroup' as revenue_category,
        'PayGroup' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'Revenue Share' as new_revenue_type,
        'PYG - Flare' as new_revenue_stream

    union all

    select
        98 as revenue_stream_id,
        'PYG - Funding Fee (Non-GPP)' as revenue_stream,
        'PayGroup' as revenue_category,
        'PayGroup' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'Payment Processing' as new_revenue_type,
        'PYG - Funding Fee (Non-GPP)' as new_revenue_stream

    union all

    select
        99 as revenue_stream_id,
        'PYSP - Payroll Platform HR Add-Ons' as revenue_stream,
        'PaySpace' as revenue_category,
        'PaySpace' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'HRIS/People Software' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'PYSP - Payroll Platform HR Add-Ons' as new_revenue_stream

    union all

    select
        100 as revenue_stream_id,
        'PYSP - HR Add-on Implementation' as revenue_stream,
        'PaySpace' as revenue_category,
        'PaySpace' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'HRIS/People Software' as business_unit,
        'Services' as new_revenue_type,
        'PYSP - HR Add-on Implementation' as new_revenue_stream

    union all

    select
        101 as revenue_stream_id,
        'PYSP - Payroll Platform Add-Ons' as revenue_stream,
        'PaySpace' as revenue_category,
        'PaySpace' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'PYSP - Payroll Platform Add-Ons' as new_revenue_stream

    union all

    select
        102 as revenue_stream_id,
        'PYSP - Payroll Platform Subscription - Lite' as revenue_stream,
        'PaySpace' as revenue_category,
        'PaySpace' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'PYSP - Payroll Platform Subscription - Lite' as new_revenue_stream

    union all

    select
        103 as revenue_stream_id,
        'PYSP - Payroll Platform Subscription - Premier' as revenue_stream,
        'PaySpace' as revenue_category,
        'PaySpace' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'PYSP - Payroll Platform Subscription - Premier' as new_revenue_stream

    union all

    select
        104 as revenue_stream_id,
        'PYSP - Serviced Payroll Platform - Master' as revenue_stream,
        'PaySpace' as revenue_category,
        'PaySpace' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'SaaS Subscription' as new_revenue_type,
        'PYSP - Serviced Payroll Platform - Master' as new_revenue_stream

    union all

    select
        105 as revenue_stream_id,
        'PYSP - Learning and Education' as revenue_stream,
        'PaySpace' as revenue_category,
        'PaySpace' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'Services' as new_revenue_type,
        'PYSP - Learning and Education' as new_revenue_stream

    union all

    select
        106 as revenue_stream_id,
        'PYSP - Payroll Implementation' as revenue_stream,
        'PaySpace' as revenue_category,
        'PaySpace' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'Services' as new_revenue_type,
        'PYSP - Payroll Implementation' as new_revenue_stream

    union all

    select
        107 as revenue_stream_id,
        'PYSP - Payroll Onboarding' as revenue_stream,
        'PaySpace' as revenue_category,
        'PaySpace' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'Services' as new_revenue_type,
        'PYSP - Payroll Onboarding' as new_revenue_stream

    union all

    select
        108 as revenue_stream_id,
        'PYSP - Payroll Parallel Run Fee' as revenue_stream,
        'PaySpace' as revenue_category,
        'PaySpace' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'Services' as new_revenue_type,
        'PYSP - Payroll Parallel Run Fee' as new_revenue_stream

    union all

    select
        109 as revenue_stream_id,
        'PYSP - Payroll Year End Closing' as revenue_stream,
        'PaySpace' as revenue_category,
        'PaySpace' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'Services' as new_revenue_type,
        'PYSP - Payroll Year End Closing' as new_revenue_stream

    union all

    select
        110 as revenue_stream_id,
        'PYSP - Professional Services' as revenue_stream,
        'PaySpace' as revenue_category,
        'PaySpace' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'Payroll' as business_unit,
        'Services' as new_revenue_type,
        'PYSP - Professional Services' as new_revenue_stream

    union all

    select
        111 as revenue_stream_id,
        'Deel Entity Setup Fee' as revenue_stream,
        'Consulting Services' as revenue_category,
        'Consulting Services' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'Incubation' as business_unit,
        'Services' as new_revenue_type,
        'Deel Entity Setup Fee' as new_revenue_stream

    union all

    select
        112 as revenue_stream_id,
        'NetX Service Fee' as revenue_stream,
        'Netx' as revenue_category,
        'Netx' as bod_revenue_category,
        'Company' as revenue_type,
        1 as active,
        true as is_mrr,
        true as is_arr,
        '2024-02-01' as valid_from,
        '2999-12-31' as valid_to,
        'Financial Services' as business_unit,
        'Client funds Interests' as new_revenue_type,
        'NetX Service Feee' as new_revenue_stream
)



select
    revenue_stream_id,
    revenue_stream,
    revenue_category,
    bod_revenue_category,
    revenue_type,
    iff(revenue_stream_id in (5, 9, 10, 28, 29, 34, 36, 40, 43, 56, 67, 70, 71, 37, 46), true, false) as is_saas,
    active,
    is_mrr,
    is_arr,
    valid_from,
    valid_to,
    business_unit,
    new_revenue_type,
    new_revenue_stream
from base_stream_union
