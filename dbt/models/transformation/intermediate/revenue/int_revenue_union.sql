-- int_revenue_union

{{
  config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
  )
}}

-- TODO:
-- Make model incremental
-- Get missing contract IDs
-- We could use a loop to simplify the unions

with revenue_union as (
    select
        null as unique_key,
        null as report_id,
        transaction_id,
        invoice_id,
        null as invoice_oid,
        contract_id,
        revenue_stream_id,
        payment_method,
        null as profile_id,
        null as team_id,
        organization_id,
        false as is_card_transaction,
        revenue_date,
        sales_revenue_date,
        'advance_fee' as type,
        currency,
        revenue_in_usd,
        amount_in_local_currency,
        fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_advance_fee') }}

    union all

    select
        unique_key,
        null as report_id,
        transaction_id,
        null as invoice_id,
        null as invoice_oid,
        null as contract_id,
        case type
            when 'Deel Inc. - New Card Fee' then 4
            when 'Deel Inc. - Card Delivery Fee' then 2
        end as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        null as organization_id,
        true as is_card_transaction,
        created_at::date as revenue_date,
        created_at::date as sales_revenue_date,
        type,
        currency, -- This should always be USD
        amount_usd,
        amount_usd as amount_in_local_currency,
        1 as fx_rate,
        null as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_deel_cards_fee') }}

    union all

    select
        unique_key,
        null as report_id,
        transaction_id,
        null as invoice_id,
        null as invoice_oid,
        contract_id,
        revenue_stream_id,
        null as payment_method,
        profile_id,
        null as team_id,
        organization_id,
        true as is_card_transaction,
        revenue_date,
        sales_revenue_date,
        null as type,
        currency,
        revenue_in_usd,
        amount_in_local_currency,
        fx_rate,
        null as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_deel_cards_interchange') }}

    union all

    select
        unique_key,
        null as report_id,
        null as transaction_id,
        null as invoice_id,
        null as invoice_oid,
        null as contract_id,
        revenue_stream_id as revenue_stream_id,
        null as payment_method,
        null as profile_id,
        null as team_id,
        null as organization_id,
        false as is_card_transaction,
        revenue_month as revenue_date,
        revenue_month as sales_revenue_date,
        'payspace' as type,
        currency,
        revenue_usd,
        amount_local as amount_in_local_currency,
        fx_rate,
        null as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_payspace') }}

    union all

    select
        unique_key,
        null as report_id,
        null as transaction_id,
        null as invoice_id,
        null as invoice_oid,
        null as contract_id,
        revenue_stream_id,
        null as payment_method,
        null as profile_id,
        null as team_id,
        null as organization_id,
        false as is_card_transaction,
        month as revenue_date,
        month as sales_revenue_date,
        'payspace' as type,
        currency,
        revenue_usd,
        monthly_amount_local as amount_in_local_currency,
        fx_rate,
        null as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_payspace_deferred') }}

    union all

    select
        null as unique_key,
        null as report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        null as contract_id,
        6 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        null as organization_id,
        false as is_card_transaction,
        created_at::date as revenue_date,
        created_at::date as sales_revenue_date,
        'dlocal' as type,
        currency,
        amount_usd,
        rev_amount as amount_in_local_currency,
        fx_rate,
        null as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_dlocal') }}

    union all

    select
        unique_key,
        null as report_id,
        transaction_id,
        invoice_id,
        null as invoice_oid,
        contract_id,
        revenue_stream_id,
        payment_method,
        null as profile_id,
        null as team_id,
        organization_id,
        false as is_card_transaction,
        revenue_date,
        sales_revenue_date,
        null as type,
        currency,
        revenue_in_usd,
        amount_in_local_currency,
        fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_contractual_rev') }}

    union all

    select
        null as unique_key,
        null as report_id,
        transaction_id,
        invoice_id,
        null as invoice_oid,
        contract_id,
        revenue_stream_id,
        payment_method,
        null as profile_id,
        null as team_id,
        organization_id,
        false as is_card_transaction,
        revenue_date,
        sales_revenue_date,
        'early_payout' as type,
        currency,
        revenue_in_usd,
        amount_in_local_currency,
        fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_early_pay_out') }}

    union all

    select
        unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        9 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        invoice_issued_at::date as revenue_date,
        invoice_issued_at::date as sales_revenue_date,
        'eor' as type,
        contract_currency,
        amount_usd,
        amount as amount_in_local_currency,
        fx_rate as fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_revenues') }}
    where
        (amount_usd > 0 or (amount_usd = 0 and mobility_revenue_usd = 0))
        and has_management_line_item = true

    union all

    select
        unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        38 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        invoice_issued_at::date as revenue_date,
        invoice_issued_at::date as sales_revenue_date,
        'eor_mobility' as type,
        contract_currency,
        mobility_revenue_usd,
        mobility_revenue as amount_in_local_currency,
        fx_rate as fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_revenues') }}
    where mobility_revenue_usd > 0


    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        case
            when revenue_product = 'plugins' then 37
            when revenue_product = 'deel_engage' then 115
        end as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        issued_at::date as revenue_date,
        paid_at::date as sales_revenue_date,
        revenue_product as type,
        currency,
        amount,
        amount as amount_in_local_currency,
        fx_rate as fx_rate,
        status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_deel_engage') }}
    where amount > 0

    union all

    select
        unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        56 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        invoice_issued_at::date as revenue_date,
        invoice_issued_at::date as sales_revenue_date,
        'eor_local_collection' as type,
        contract_currency,
        local_collection_fee_usd,
        local_collection_fee as amount_in_local_currency,
        fx_rate as fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_revenues') }}
    where local_collection_fee_usd > 0

    union all

    select
        unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        57 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        invoice_issued_at::date as revenue_date,
        invoice_issued_at::date as sales_revenue_date,
        'eor_offboarding_fee' as type,
        contract_currency,
        off_boarding_fee_usd,
        off_boarding_fee as amount_in_local_currency,
        fx_rate as fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_revenues') }}
    where off_boarding_fee > 0

    union all

    select
        unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        58 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        invoice_issued_at::date as revenue_date,
        invoice_issued_at::date as sales_revenue_date,
        'eor_offcycle_payroll_fee' as type,
        contract_currency,
        anytime_payroll_fee_usd,
        anytime_payroll_fee as amount_in_local_currency,
        fx_rate as fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_revenues') }}
    where anytime_payroll_fee > 0

    union all

    select
        unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        59 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        invoice_issued_at::date as revenue_date,
        invoice_issued_at::date as sales_revenue_date,
        'eor_setup_fee' as type,
        contract_currency,
        setup_fee_usd,
        setup_fee as amount_in_local_currency,
        fx_rate as fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_revenues') }}
    where setup_fee > 0

    union all

    select
        unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        60 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        invoice_issued_at::date as revenue_date,
        invoice_issued_at::date as sales_revenue_date,
        'eor_setup_fee' as type,
        contract_currency,
        wet_ink_fee_usd,
        wet_ink_fee as amount_in_local_currency,
        fx_rate as fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_revenues') }}
    where wet_ink_fee > 0

    union all

    select
        unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        62 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        invoice_issued_at::date as revenue_date,
        invoice_issued_at::date as sales_revenue_date,
        'eor_foreign_currency_contract_fee' as type,
        contract_currency,
        foreign_currency_contract_fee_usd,
        foreign_currency_contract_fee as amount_in_local_currency,
        fx_rate as fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_revenues') }}
    where foreign_currency_contract_fee > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        10 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        invoice_issued_at::date as revenue_date,
        invoice_issued_at::date as sales_revenue_date,
        'pension' as type,
        invoice_currency as currency,
        pension_fee_usd,
        pension_fee as amount_in_local_currency,
        fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_benefit_hourly_reports') }}
    where pension_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        10 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        invoice_issued_at::date as revenue_date,
        invoice_issued_at::date as sales_revenue_date,
        'health_fee' as type,
        invoice_currency as currency,
        health_fee_usd,
        health_fee as amount_in_local_currency,
        fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_benefit_hourly_reports') }}
    where health_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        10 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        invoice_issued_at::date as revenue_date,
        invoice_issued_at::date as sales_revenue_date,
        'health_fee' as type,
        invoice_currency as currency,
        life_insurance_fee_usd,
        life_insurance_fee as amount_in_local_currency,
        fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_benefit_hourly_reports') }}
    where life_insurance_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        9 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        invoice_issued_at::date as revenue_date,
        invoice_issued_at::date as sales_revenue_date,
        'eor' as type,
        contract_currency,
        amount_usd,
        amount_usd as amount_in_local_currency,
        1 as fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_revenues_service_report') }}
    where
        (amount_usd > 0 or (amount_usd = 0 and mobility_revenue_usd = 0))
        and has_management_line_item = true

    union all
    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        38 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        invoice_issued_at::date as revenue_date,
        invoice_issued_at::date as sales_revenue_date,
        'eor_mobility' as type,
        contract_currency,
        mobility_revenue_usd,
        mobility_revenue_usd as amount_in_local_currency,
        1 as fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_revenues_service_report') }}
    where mobility_revenue_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        56 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        invoice_issued_at::date as revenue_date,
        invoice_issued_at::date as sales_revenue_date,
        'eor_local_collection' as type,
        contract_currency,
        local_collection_fee_usd,
        local_collection_fee_usd as amount_in_local_currency,
        fx_rate as fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_revenues_service_report') }}
    where local_collection_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        57 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        invoice_issued_at::date as revenue_date,
        invoice_issued_at::date as sales_revenue_date,
        'eor_offboarding_fee' as type,
        contract_currency,
        off_boarding_fee_usd,
        off_boarding_fee_usd as amount_in_local_currency,
        1 as fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_revenues_service_report') }}
    where off_boarding_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        58 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        invoice_issued_at::date as revenue_date,
        invoice_issued_at::date as sales_revenue_date,
        'eor_offcycle_payroll_fee' as type,
        contract_currency,
        anytime_payroll_fee_usd,
        anytime_payroll_fee_usd as amount_in_local_currency,
        1 as fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_revenues_service_report') }}
    where anytime_payroll_fee_usd > 0


    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        59 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        invoice_issued_at::date as revenue_date,
        invoice_issued_at::date as sales_revenue_date,
        'eor_setup_fee' as type,
        contract_currency,
        setup_fee_usd,
        setup_fee_usd as amount_in_local_currency,
        1 as fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_revenues_service_report') }}
    where setup_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        60 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        invoice_issued_at::date as revenue_date,
        invoice_issued_at::date as sales_revenue_date,
        'eor_wet_ink_fee' as type,
        contract_currency,
        wet_ink_fee_usd,
        wet_ink_fee_usd as amount_in_local_currency,
        1 as fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_revenues_service_report') }}
    where wet_ink_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        62 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        invoice_issued_at::date as revenue_date,
        invoice_issued_at::date as sales_revenue_date,
        'eor_foreign_currency_contract_fee' as type,
        contract_currency,
        foreign_currency_contract_fee_usd,
        foreign_currency_contract_fee_usd as amount_in_local_currency,
        1 as fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_revenues_service_report') }}
    where foreign_currency_contract_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        73 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        issued_at::date as revenue_date,
        issued_at::date as sales_revenue_date,
        'eor_peo' as type,
        currency,
        peo_fee_usd,
        peo_fee as amount_in_local_currency,
        1 as fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_peo') }}
    where peo_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        10 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        invoice_issued_at::date as revenue_date,
        invoice_issued_at::date as sales_revenue_date,
        'pension' as type,
        invoice_currency as currency,
        pension_fee_usd,
        pension_fee_usd as amount_in_local_currency,
        1 as fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_benefit_service_reports') }}
    where pension_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        10 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        invoice_issued_at::date as revenue_date,
        invoice_issued_at::date as sales_revenue_date,
        'health_fee' as type,
        invoice_currency as currency,
        health_fee_usd,
        health_fee_usd as amount_in_local_currency,
        1 as fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_benefit_service_reports') }}
    where health_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        10 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        invoice_issued_at::date as revenue_date,
        invoice_issued_at::date as sales_revenue_date,
        'life_insurance' as type,
        invoice_currency as currency,
        life_insurance_fee_usd,
        life_insurance_fee_usd as amount_in_local_currency,
        1 as fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_benefit_service_reports') }}
    where life_insurance_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        68 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        issued_at::date as revenue_date,
        paid_at::date as sales_revenue_date,
        'eor_setup_fee' as type,
        contract_currency,
        custom_fee_usd,
        custom_fee as amount_in_local_currency,
        1 as fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_custom_domain') }}
    where custom_fee > 0

    union all

    select
        null as unique_key,
        null as report_id,
        transaction_id,
        invoice_id,
        null as invoice_oid,
        contract_id,
        revenue_stream_id,
        payment_method,
        null as profile_id,
        null as team_id,
        organization_id,
        false as is_card_transaction,
        revenue_date,
        sales_revenue_date,
        'fx_advance_fee' as type,
        currency,
        revenue_in_usd,
        amount_in_local_currency,
        fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_fx_advance_fee') }}

    union all

    select
        null as unique_key,
        null as report_id,
        transaction_id,
        null as invoice_id,
        null as invoice_oid,
        contract_id,
        revenue_stream_id,
        null as payment_method,
        profile_id,
        null as team_id,
        organization_id,
        true as is_card_transaction,
        revenue_date,
        sales_revenue_date,
        null as type,
        currency,
        revenue_in_usd,
        amount_in_local_currency,
        fx_rate,
        null as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_fx_deel_card') }}

    union all

    select
        null as unique_key,
        null as report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        null as contract_id,
        15 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        null as organization_id,
        false as is_card_transaction,
        paid_at::date as revenue_date,
        paid_at::date as sales_revenue_date,
        'fx_deel_crypto' as type,
        currency,
        amount_usd,
        rev_amount as amount_in_local_currency,
        fx_rate,
        null as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_fx_deel_crypto') }}

    union all

    select
        unique_key,
        null as report_id,
        transaction_id,
        invoice_id,
        null as invoice_oid,
        contract_id,
        revenue_stream_id,
        payment_method,
        profile_id,
        null as team_id,
        organization_id,
        false as is_card_transaction,
        revenue_date,
        sales_revenue_date,
        'fx_pay_in_spread' as type,
        currency,
        revenue_in_usd,
        amount_in_local_currency,
        fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_payins') }}

    union all

    select
        null as unique_key,
        null as report_id,
        transaction_id,
        invoice_id,
        null as invoice_oid,
        contract_id,
        revenue_stream_id,
        payment_method,
        null as profile_id,
        null as team_id,
        organization_id,
        false as is_card_transaction,
        revenue_date,
        sales_revenue_date,
        null as type,
        currency,
        revenue_in_usd,
        amount_in_local_currency,
        fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_fx_pay_out') }}

    union all

    select
        null as unique_key,
        null as report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        null as contract_id,
        20 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        null as organization_id,
        false as is_card_transaction,
        paid_at::date as revenue_date,
        paid_at::date as sales_revenue_date,
        'payment_fees' as type,
        currency,
        amount_usd,
        amount as amount_in_local_currency,
        fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_payment_fees') }}

    union all

    select
        null as unique_key,
        null as report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        null as contract_id,
        case payment_method
            when 'payoneer' then 21
            when 'payoneer_bank_transfer' then 22
            when 'pay_pal' then 27
        end as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        null as organization_id,
        false as is_card_transaction,
        paid_at::date as revenue_date,
        paid_at::date as sales_revenue_date,
        payment_method as type,
        currency,
        amount_usd,
        rev_amount as amount_in_local_currency,
        fx_rate,
        null as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_third_party_transactions') }}

    union all

    select
        unique_key,
        null as report_id,
        transaction_id,
        invoice_id,
        null as invoice_oid,
        contract_id,
        revenue_stream_id,
        payment_method,
        null as profile_id,
        null as team_id,
        organization_id,
        false as is_card_transaction,
        revenue_date,
        sales_revenue_date,
        'ic' as type,
        currency,
        revenue_in_usd,
        amount_in_local_currency,
        fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_saas_fees_and_premium') }}

    union all

    select
        unique_key,
        null as report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        iff(is_deel_shield = true, 5, 29) as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        issued_at::date as revenue_date,
        paid_at::date as sales_revenue_date,
        'service_fees' as type,
        currency,
        amount_usd,
        deel_fee as amount_in_local_currency,
        fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_service_fees') }}

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        shield_source_contract_id,
        5 as revenue_stream_id, -- new shield model
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        issued_at::date as revenue_date,
        issued_at::date as sales_revenue_date,
        'deel_shield' as type,
        invoice_item_currency as currency,
        management_fee_usd,
        management_fee,
        fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_shield_new_model') }}

    union all

    select
        null as unique_key,
        null as report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        null as contract_id,
        30 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        null as organization_id,
        false as is_card_transaction,
        paid_at::date as revenue_date,
        paid_at::date as sales_revenue_date,
        'transferwise_fee' as type,
        currency,
        amount_usd,
        rev_amount as amount_in_local_currency,
        fx_rate,
        null as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_transferwise_fee') }}

    union all

    select
        null as unique_key,
        null as report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        null as contract_id,
        31 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        null as organization_id,
        false as is_card_transaction,
        paid_at::date as revenue_date,
        paid_at::date as sales_revenue_date,
        'transferwise' as type,
        'USD' as currency, -- The currency conversions are hard coded
        amount_usd,
        amount_usd as amount_in_local_currency,
        1 as fx_rate,
        null as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_transferwise_revenue') }}

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        40 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        issued_at::date as revenue_date,
        issued_at::date as sales_revenue_date,
        type,
        currency,
        hofy_monthly_fee_usd,
        hofy_monthly_fee as amount_in_local_currency,
        fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_hofy_equipment_hourly_report') }}
    where hofy_monthly_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        40 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        issued_at::date as revenue_date,
        issued_at::date as sales_revenue_date,
        type,
        currency,
        hofy_monthly_fee_usd,
        hofy_monthly_fee as amount_in_local_currency,
        fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_hofy_equipment_service_report') }}
    where hofy_monthly_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        69 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        issued_at::date as revenue_date,
        issued_at::date as sales_revenue_date,
        type,
        currency,
        hofy_termination_fee_usd,
        hofy_termination_fee as amount_in_local_currency,
        fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_hofy_equipment_hourly_report') }}
    where hofy_termination_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        69 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        issued_at::date as revenue_date,
        issued_at::date as sales_revenue_date,
        type,
        currency,
        hofy_termination_fee_usd,
        hofy_termination_fee as amount_in_local_currency,
        fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_hofy_equipment_service_report') }}
    where hofy_termination_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        70 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        recognition_month as revenue_date,
        recognition_month as sales_revenue_date,
        type,
        currency,
        hofy_upfront_monthly_fee,
        hofy_upfront_monthly_fee_usd as amount_in_local_currency,
        fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_hofy_upfront_subs_service_report') }}
    where hofy_upfront_monthly_fee > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        70 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        recognition_month as revenue_date,
        recognition_month as sales_revenue_date,
        type,
        currency,
        hofy_upfront_monthly_fee_usd,
        hofy_upfront_monthly_fee as amount_in_local_currency,
        fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_hofy_upfront_subs_hourly_report') }}
    where hofy_upfront_monthly_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        43 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        issued_at::date as revenue_date,
        issued_at::date as sales_revenue_date,
        type,
        currency,
        amount_usd,
        rev_amount as amount_in_local_currency,
        fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_wework_passes') }}

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        43 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        issued_at::date as revenue_date,
        issued_at::date as sales_revenue_date,
        type,
        currency,
        amount_usd,
        rev_amount as amount_in_local_currency,
        fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_wework_passes_non_eor') }}

    union all

    select
        null as unique_key,
        null as report_id,
        null as transaction_id,
        invoice_id,
        invoice_oid,
        null as contract_id,
        revenue_stream_id,
        null as payment_method,
        null as profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        revenue_date,
        sales_revenue_date,
        type,
        currency,
        amount_usd,
        amount_in_local_currency,
        1 as fx_rate,
        null as status,
        'Regular revenue' as modification_category
    from {{ source('google_sheets', 'revenues_manual_input') }}
    --remove payspace revenues for every month but February. Other months are automated now
    where
        not
        (
            revenue_date between '2024-02-26' and current_date
            and revenue_stream_id in (86, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110)
        )

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        63 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        issued_at::date as revenue_date,
        paid_at::date as sales_revenue_date,
        'us_payroll_platform_fee' as type,
        contract_currency,
        us_payroll_platform_fee_usd,
        us_payroll_platform_fee as amount_in_local_currency,
        c_fx_rate as fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_us_payroll') }}
    where us_payroll_platform_fee > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        64 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        issued_at::date as revenue_date,
        paid_at::date as sales_revenue_date,
        'us_payroll_payroll_registration_setup_fee' as type,
        contract_currency,
        us_payroll_payroll_registration_setup_fee_usd,
        us_payroll_payroll_registration_setup_fee as amount_in_local_currency,
        c_fx_rate as fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_us_payroll') }}
    where us_payroll_payroll_registration_setup_fee > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        65 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        issued_at::date as revenue_date,
        paid_at::date as sales_revenue_date,
        'us_payroll_franchise_registration_setup_fee' as type,
        contract_currency,
        us_payroll_franchise_registration_setup_fee_usd,
        us_payroll_franchise_registration_setup_fee as amount_in_local_currency,
        c_fx_rate as fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_us_payroll') }}
    where us_payroll_franchise_registration_setup_fee > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        67 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        issued_at::date as revenue_date,
        paid_at::date as sales_revenue_date,
        'TravelInsurance' as type,
        currency as contract_currency,
        travel_insurance_monthly_fee_usd,
        travel_insurance_monthly_fee as amount_in_local_currency,
        _fx_rate as fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_travel_insurance_hourly_report') }}
    where travel_insurance_monthly_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        67 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        issued_at::date as revenue_date,
        paid_at::date as sales_revenue_date,
        'TravelInsurance' as type,
        currency as contract_currency,
        travel_insurance_monthly_fee_usd,
        travel_insurance_monthly_fee as amount_in_local_currency,
        fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_travel_insurance_service_report') }}
    where travel_insurance_monthly_fee > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        71 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        issued_at::date as revenue_date,
        paid_at::date as sales_revenue_date,
        'TravelInsurance' as type,
        currency as contract_currency,
        travel_insurance_upfront_monthly_fee_usd,
        travel_insurance_upfront_monthly_fee as amount_in_local_currency,
        _fx_rate as fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_travel_insurance_upfront_subs_hourly_report') }}
    where travel_insurance_upfront_monthly_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        71 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        issued_at::date as revenue_date,
        paid_at::date as sales_revenue_date,
        'TravelInsurance' as type,
        currency as contract_currency,
        travel_insurance_upfront_monthly_fee_usd,
        travel_insurance_upfront_monthly_fee as amount_in_local_currency,
        fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_travel_insurance_upfront_subs_service_report') }}
    where travel_insurance_upfront_monthly_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        75 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        invoice_issued_at::date as revenue_date,
        invoice_issued_at::date as sales_revenue_date,
        'eor_mass_termination_fee' as type,
        invoice_currency as contract_currency,
        eor_mass_termination_fee_usd,
        eor_mass_termination_fee_usd as amount_in_local_currency,
        fx_rate,
        invoice_status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_revenues_service_report') }}
    where eor_mass_termination_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        76 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        issued_at::date as revenue_date,
        issued_at::date as sales_revenue_date,
        'late_payment_fee' as type,
        currency as contract_currency,
        late_payment_fee_usd,
        late_payment_fee as amount_in_local_currency,
        fx_rate,
        status as invoice_status,
        'Regular revenue' as modification_category
    from {{ ref('rev_late_payment_fees') }}
    where late_payment_fee_usd > 0

    union all

    select
        unique_key,
        null as report_id,
        transaction_id,
        invoice_id,
        null as invoice_oid,
        contract_id,
        revenue_stream_id,
        payment_method,
        null as profile_id,
        null as team_id,
        organization_id,
        false as is_card_transaction,
        revenue_date,
        sales_revenue_date,
        null as type,
        currency,
        revenue_in_usd,
        amount_in_local_currency,
        fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_background_checks') }}

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        case
            when gp_fee_type = 'gp_payroll_employee_fee' then 36
            when gp_fee_type = 'gp_onboarding_offboarding_fee' then 45
            when gp_fee_type = 'gp_payroll_funding_fee' then 46
            when gp_fee_type = 'gp_payroll_entity_setup_fee' then 51
            when gp_fee_type = 'gp_new_reports_fee' then 54
            when gp_fee_type = 'gp_add_ons' then 78
            when gp_fee_type = 'gp_yearly_closing_fee' then 79
            when gp_fee_type = 'gp_parallel_run_fee' then 80
        end as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        revenue_date,
        paid_at::date as sales_revenue_date,
        invoice_item_type as type,
        invoice_currency as currency,
        gp_fee_usd as amount_usd,
        gp_fee as amount_in_local_currency,
        c_fx_rate as fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_gp') }}
    --revenue gp automated starts in December 2023. Previously the source was manually revenue streams coming from finance
    where
        gp_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        case
            when type = 'equity_annual_subscription_fee' then 42
            when type = 'equity_implementation_fee' then 81
            when type = 'equity_eor_per_head_fee' then 82
            when type = 'equity_maintenance_fee' then 83
        end as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        recognition_date as revenue_date,
        recognition_date as sales_revenue_date,
        type,
        currency,
        equity_monthly_fee_usd as amount_usd,
        equity_monthly_fee_usd as amount_in_local_currency,
        _fx_rate as fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_equity') }}
    --revenue equity automated starts in Feb 2024. Previously the source was manually revenue streams coming from finance
    where
        issued_at >= '2024-02-01'
        and equity_monthly_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        case
            when type = 'global_hr_consulting_monthly_subscription_fee' then 48
            when type = 'global_hr_consulting_project_fee' then 84
            when type = 'global_hr_consulting_annual_subscription_fee' then 85
            when type = 'global_hr_consulting_managed_hr_monthly_subscription_fee' then 114
        end as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        recognition_date as revenue_date,
        recognition_date as sales_revenue_date,
        type,
        currency,
        global_hr_monthly_fee_usd as amount_usd,
        global_hr_monthly_fee_usd as amount_in_local_currency,
        _fx_rate as fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_global_hr') }}
    --revenue global hr automated starts in Feb 2024. Previously the source was manually revenue streams coming from finance
    where
        issued_at >= '2024-02-01'
        and global_hr_monthly_fee_usd > 0

    union all

    select
        null as unique_key,
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        case
            when type = 'deel_entity_setup_fee' then 111
            when type = 'netx_fee' then 112
            when type = 'office_solution_fee' then 113
        end as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        issued_at::date as revenue_date,
        paid_at::date as sales_revenue_date,
        type,
        currency,
        miscellaneous_fee_usd as amount_usd,
        miscellaneous_fee_usd as amount_in_local_currency,
        fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_miscellaneous_fees') }}
    where
        issued_at >= '2024-02-01'
        and miscellaneous_fee_usd > 0

    union all

    select
        null as unique_key,
        null as report_id,
        null as transaction_id,
        null as invoice_id,
        null as invoice_oid,
        null as contract_id,
        revenue_stream_id,
        null as payment_method,
        null as profile_id,
        null as team_id,
        organization_id,
        false as is_card_transaction,
        revenue_date,
        revenue_date as sales_revenue_date,
        type,
        currency,
        revenue_in_usd,
        revenue_in_usd as amount_in_local_currency,
        fx_rate,
        null as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_deel_it') }}

),

profiles_to_split_input as ( -- prevention in case base_profile_team_mapping will have refresh issues
    select
        profile_id,
        date,
        profile_type,
        team_id,
        sum(count(*)) over (partition by profile_id, date, profile_type) as team_count
    from {{ ref('base_profile_team_mapping') }}
    group by 1, 2, 3, 4
),

org_map as (
    select
        date,
        contractor_profile_id,
        organization_id,
        count(*) over (partition by contractor_profile_id, date) as org_count
    from {{ ref('temp_contract_profile_org_mapping') }}
    group by 1, 2, 3
),

teams as (
    select
        team_id,
        organization_id,
        count(organization_id) over (partition by team_id) as count_orgs
    from {{ ref('stg_deel_public__teams') }}
),

final as (
    select distinct
        coalesce(manual_shift.shifted_revenue_date, revenue_union.revenue_date)::date as revenue_date,
        revenue_union.sales_revenue_date,
        revenue_union.revenue_stream_id,
        revenue_union.transaction_id,
        revenue_union.invoice_id,
        revenue_union.invoice_oid,
        revenue_union.contract_id,
        coalesce(revenue_union.team_id, prof_split.team_id) as team_id,
        revenue_union.is_card_transaction,
        revenue_union.profile_id::int as profile_id,
        revenue_union.report_id,
        org_map.org_count,
        prof_split.team_count,
        case
            when revenue_union.revenue_stream_id = 5 and coalesce(revenue_union.team_id, prof_split.team_id) = 28804 then 7594
            when revenue_union.revenue_stream_id = 5 and coalesce(revenue_union.team_id, prof_split.team_id) = 110111 then 25710
            when revenue_union.revenue_stream_id = 5 and coalesce(revenue_union.team_id, prof_split.team_id) = 110113 then 25022
            when revenue_union.revenue_stream_id = 5 and coalesce(revenue_union.team_id, prof_split.team_id) = 110116 then 3562
            when revenue_union.revenue_stream_id = 5 and coalesce(revenue_union.team_id, prof_split.team_id) = 110293 then 9644
            when revenue_union.revenue_stream_id = 5 and coalesce(revenue_union.team_id, prof_split.team_id) = 110447 then 28893
            when revenue_union.revenue_stream_id = 5 and coalesce(revenue_union.team_id, prof_split.team_id) = 112149 then 5123
            when revenue_union.revenue_stream_id = 5 and coalesce(revenue_union.team_id, prof_split.team_id) = 112592 then 26627
            -- bug found in those revenue streams where the qty of orgs is teams structure is smaller than the one on profile to org mapping
            -- so we are adding this condition to streams 2,4,8 as a way to prevent that
            when revenue_union.revenue_stream_id in (2, 4, 8) and coalesce(prof_split.team_count, org_map.org_count) > teams.count_orgs
                then org_map.organization_id
            else coalesce(teams.organization_id, org_map.organization_id, revenue_union.organization_id)
        end as organization_id,
        revenue_union.type as revenue_stream_type,
        revenue_union.payment_method,
        profile.created_at as profile_created_date,
        revenue_union.revenue_in_usd / coalesce(prof_split.team_count, org_map.org_count, 1) as revenue_in_usd,
        revenue_union.amount_in_local_currency / coalesce(prof_split.team_count, org_map.org_count, 1) as revenue_in_local_currency,
        revenue_union.currency,
        revenue_union.fx_rate,
        revenue_union.status,
        revenue_union.modification_category,
        coalesce(
            manual_shift.invoice_id = revenue_union.invoice_id
            and manual_shift.revenue_stream_id = revenue_union.revenue_stream_id, false
        ) as is_revenue_switched,
        count(*) over (partition by revenue_union.revenue_stream_id, to_char(revenue_union.revenue_date, 'YYYY-MM')) as rows_in_mth_per_rev_stream,
        case
            when
                to_char(revenue_union.revenue_date, 'YYYY-MM') = '2023-04' and revenue_union.revenue_stream_id = 36
                then (revenue_union.revenue_in_usd / coalesce(prof_split.team_count, 1)) + (56069 / rows_in_mth_per_rev_stream)
            when
                to_char(revenue_union.revenue_date, 'YYYY-MM') = '2023-04' and revenue_union.revenue_stream_id = 52
                then (revenue_union.revenue_in_usd / coalesce(prof_split.team_count, 1)) + (133722 / rows_in_mth_per_rev_stream)
            else (revenue_union.revenue_in_usd / coalesce(prof_split.team_count, 1))
        end as revenue_in_usd_new,
        revenue_in_usd_new as mrr_in_usd_new,
        case
            when
                to_char(revenue_union.revenue_date, 'YYYY-MM') = '2023-03' and revenue_union.revenue_stream_id = 36
                then ((revenue_union.revenue_in_usd / coalesce(prof_split.team_count, 1)) * 12 + (100291 / rows_in_mth_per_rev_stream))
            when
                to_char(revenue_union.revenue_date, 'YYYY-MM') = '2023-04' and revenue_union.revenue_stream_id = 36
                then ((revenue_union.revenue_in_usd / coalesce(prof_split.team_count, 1)) + (56069 / rows_in_mth_per_rev_stream)) * 12
            when
                to_char(revenue_union.revenue_date, 'YYYY-MM') = '2023-03' and revenue_union.revenue_stream_id = 52
                then ((revenue_union.revenue_in_usd / coalesce(prof_split.team_count, 1)) * 12 - (367443 / rows_in_mth_per_rev_stream))
            when
                to_char(revenue_union.revenue_date, 'YYYY-MM') = '2023-04' and revenue_union.revenue_stream_id = 52
                then
                    (
                        (revenue_union.revenue_in_usd / coalesce(prof_split.team_count, 1)) * 12
                        + (33430 / rows_in_mth_per_rev_stream)
                        + (133722 / rows_in_mth_per_rev_stream) * 12
                    )
            else (revenue_union.revenue_in_usd / coalesce(prof_split.team_count, 1)) * 12
        end as arr_in_usd_new,
        rs.business_unit,
        rs.primary_product_code,
        rs.new_revenue_type,
        rs.governing_company,
        revenue_union.unique_key
    from
        revenue_union
        left join {{ ref('stg_deel_public__profile') }} as profile
            on revenue_union.profile_id = profile.profile_id
        left join org_map
            on
                revenue_union.revenue_date::date = org_map.date
                and revenue_union.profile_id = org_map.contractor_profile_id

        left join profiles_to_split_input as prof_split
            on
                revenue_union.profile_id = prof_split.profile_id
                and revenue_union.revenue_date::date = prof_split.date
                and profile.profile_type = prof_split.profile_type
                and profile.profile_type = 'contractor'
                and revenue_union.team_id is null
        left join teams
            on
                teams.team_id = coalesce(revenue_union.team_id, prof_split.team_id)
        left join {{ ref('revenue_manual_shifted_invoices') }} as manual_shift
            on
                revenue_union.invoice_id = manual_shift.invoice_id
                and revenue_union.revenue_stream_id = manual_shift.revenue_stream_id
        left join {{ ref('stg_deel_revenue__revenue_streams') }} as rs
            on revenue_union.revenue_stream_id = rs.revenue_stream_id

    where
        coalesce(revenue_union.profile_id, 0) != 122243 -- https://letsdeel.atlassian.net/browse/DR-1815
        and {{ filter_out_test_profile_id('revenue_union.profile_id') }} -- TODO: this should be only in one place before/after snapshot
        and {{ filter_out_test_contract_id('revenue_union.contract_id') }} -- TODO: this should be only in one place before/after snapshot
)

select
--adding the revenue key after all the transformations avoiding duplicates
       {{ dbt_utils.generate_surrogate_key(
            ['transaction_id',
            'invoice_id',
            'contract_id',
            'revenue_date',
            'revenue_stream_id',
            'team_id',
            'revenue_stream_type',
            'report_id',
            'revenue_in_usd',
            'organization_id',
            'unique_key']
        ) }} as revenue_key,
    *
from final
