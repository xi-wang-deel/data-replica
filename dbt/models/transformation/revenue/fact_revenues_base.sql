-- fact_revenues_base.sql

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

{%- if is_incremental() -%}
    {%- set date_query -%}
        select max(revenue_date) from {{ this }}
    {% endset %}

    {%- if execute -%}
        {%- set date_result = run_query(date_query) -%}
        {%- set processing_date = date_result.columns[0].values()[0] -%}

        {{ log("Processing date: " ~ processing_date, True) }}
    {% endif %}
{% endif %}


{%- if var('lookup_date') -%}
    {%- set max_date = var('lookup_date') -%}
{% else %}
    {%- set max_date = modules.datetime.date.today() -%}
{% endif %}

{%- if execute -%}
    {{ log("Using max date: " ~ max_date, True) }} --noqa: PRS
{% endif %}


with revenue_union as (
    select
        null as report_id,
        transaction_id,
        invoice_id,
        null as invoice_oid,
        null as contract_id,
        1 as revenue_stream_id,
        null as payment_method,
        profile_id::int as profile_id,
        team_id,
        null as organization_id,
        false as is_card_transaction,
        created_at::date as revenue_date,
        created_at::date as sales_revenue_date,
        'advance_fee' as type,
        currency, -- This should always be USD
        amount_usd as revenue_in_usd,
        amount_usd as amount_in_local_currency,
        1 as fx_rate,
        null as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_advance_fee') }}
    where
        revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all
    select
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
    where
        revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all
    select
        null as report_id,
        transaction_id,
        null as invoice_id,
        null as invoice_oid,
        null as contract_id,
        3 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        null as organization_id,
        true as is_card_transaction,
        created_at::date as revenue_date,
        created_at::date as sales_revenue_date,
        'card_interchange' as type,
        currency,
        amount_usd,
        amount as amount_in_local_currency,
        fx_rate,
        null as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_deel_cards_interchange') }}
    where
        revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all
    select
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
    where
        revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all
    select
        null as report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        null as contract_id,
        case revenue_stream_type
            when 'dpa_agreement' then 7
            when 'equipment' then 11
        end as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        created_at::date as revenue_date,
        created_at::date as sales_revenue_date,
        revenue_stream_type as type,
        currency,
        amount_usd,
        amount_usd as amount_in_local_currency,
        1 as fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_contractual_rev') }}
    where
        revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all
    select
        null as report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        null as contract_id,
        8 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        created_at::date as revenue_date,
        created_at::date as sales_revenue_date,
        'early_pay_out' as type,
        currency,
        amount_usd,
        rev_amount as amount_in_local_currency,
        fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_early_pay_out') }}
    where
        revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all
    select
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
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all
    select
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
    where
        mobility_revenue_usd > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        37 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        issued_at::date as revenue_date,
        paid_at::date as sales_revenue_date,
        'deel_engage' as type,
        currency,
        deel_engage_fee_usd,
        deel_engage_fee as amount_in_local_currency,
        fx_rate as fx_rate,
        status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_deel_engage') }}
    where
        deel_engage_fee_usd > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        local_collection_fee_usd > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        off_boarding_fee > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        anytime_payroll_fee > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        setup_fee > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        wet_ink_fee > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        foreign_currency_contract_fee > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
        div0null(pension_fee_usd, fx_rate) as amount_in_local_currency,
        fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_benefit_hourly_reports') }}
    where
        pension_fee_usd > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all
    select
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
        div0null(health_fee_usd, fx_rate) as amount_in_local_currency,
        fx_rate,
        invoice_status as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_eor_benefit_hourly_reports') }}
    where
        health_fee_usd > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all
    select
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
    where
        mobility_revenue_usd > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
       and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        local_collection_fee_usd > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        off_boarding_fee_usd > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
         and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        anytime_payroll_fee_usd > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
         and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        setup_fee_usd > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
         and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        wet_ink_fee_usd > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
         and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        foreign_currency_contract_fee_usd > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
         and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        peo_fee_usd > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        pension_fee_usd > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
         and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        health_fee_usd > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
         and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        custom_fee > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
        null as report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        null as contract_id,
        12 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        null as organization_id,
        false as is_card_transaction,
        created_at::date as revenue_date,
        created_at::date as sales_revenue_date,
        'fx_advance_fee' as type,
        currency,
        amount_usd,
        rev_amount as amount_in_local_currency,
        fx_rate,
        null as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_fx_advance_fee') }}
    where
        revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all
    select
        null as report_id,
        transaction_id,
        null as invoice_id,
        null as invoice_oid,
        null as contract_id,
        case revenue_type
            when 'deel_card' then 13
            when 'expenditure' then 14
        end as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        null as organization_id,
        true as is_card_transaction,
        created_at::date as revenue_date,
        created_at::date as sales_revenue_date,
        revenue_type as type,
        currency,
        amount_usd,
        amount_usd as amount_in_local_currency,
        div0null(amount, coalesce(coalesce(amount_usd, 0), 1)) as fx_rate,
        null as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_fx_deel_card') }}
    where
        revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all
    select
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
    where
        revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all
    select
        null as report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        null as contract_id,
        16 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        paid_at::date as revenue_date,
        paid_at::date as sales_revenue_date,
        'fx_pay_in_spread' as type,
        currency,
        amount_usd,
        rev_amount as amount_in_local_currency,
        fx_rate,
        null as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_fx_pay_in_spread') }}
    where
        revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all
    select
        null as report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        null as contract_id,
        case payment_type
            when 'fx_spread' then 17
            when 'exchange_fixed' then 23
            when 'exchange_variable' then 24
            when 'provider_fixed' then 25
            when 'provider_variable' then 26
            when 'provider_crossborder' then 77
        end as revenue_stream_id,
        payment_method,
        profile_id,
        team_id,
        null as organization_id,
        false as is_card_transaction,
        paid_at::date as revenue_date,
        paid_at::date as sales_revenue_date,
        payment_type as type,
        currency,
        amount_usd,
        amount as amount_in_local_currency,
        fx_rate,
        null as status,
        'Regular revenue' as modification_category
    from {{ ref('rev_fx_pay_out') }}
    where
        revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all
    select
        null as report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        null as contract_id,
        case provider_type
            when 'Fixed' then 18
            when 'Variable' then 19
        end as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        paid_at::date as revenue_date,
        paid_at::date as sales_revenue_date,
        provider_type as type,
        currency,
        amount_usd,
        amount as amount_in_local_currency,
        fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_pay_in_provider') }}
    where
        revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all
    select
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
    where
        revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all
    select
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
    where
        revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all
    select
        null as report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        real_contract_id as contract_id,
        iff(is_deel_shield = true, 5, iff(saas_type = 'deel_premium', 34, 28)) as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        issued_at::date as revenue_date,
        paid_at::date as sales_revenue_date,
        saas_type,
        currency,
        amount_usd,
        rev_amount as amount_in_local_currency,
        fx_rate,
        status,
        modification_category
    from {{ ref('rev_saas_fees_and_premium') }}
    where
        revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all
    select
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
    where
        revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all
    select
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
    where
        revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all
    select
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
    where
        revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all
    select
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
    where
        revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        revenue_date <= '{{ max_date }}'
        {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}
        and hofy_monthly_fee_usd > 0

    union all

    select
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
    where
        revenue_date <= '{{ max_date }}'
        {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}
        and hofy_monthly_fee_usd > 0

    union all

    select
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
    where
        revenue_date <= '{{ max_date }}'
        {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}
        and hofy_termination_fee_usd > 0

    union all

    select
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
    where
        revenue_date <= '{{ max_date }}'
        {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}
        and hofy_termination_fee_usd > 0

    union all

    select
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
    where
        revenue_date <= '{{ max_date }}'
        {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}
        and hofy_upfront_monthly_fee > 0

    union all

    select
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
    where
        revenue_date <= '{{ max_date }}'
        {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}
        and hofy_upfront_monthly_fee_usd > 0

    union all

    select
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
    where
        revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}


    union all

    select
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
    where
        revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        _row != '617'
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        us_payroll_platform_fee > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        us_payroll_payroll_registration_setup_fee > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        us_payroll_franchise_registration_setup_fee > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        travel_insurance_monthly_fee_usd > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        travel_insurance_monthly_fee > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        travel_insurance_upfront_monthly_fee_usd > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        travel_insurance_upfront_monthly_fee_usd > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        eor_mass_termination_fee_usd > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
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
    where
        late_payment_fee_usd > 0
        and revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}

    union all

    select
        null as report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        44 as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        paid_at::date as revenue_date,
        issued_at::date as sales_revenue_date,
        type,
        currency,
        amount_usd,
        rev_amount as amount_in_local_currency,
        fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_background_checks') }}
    where
        revenue_date <= '{{ max_date }}'
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}
{# note: commented-out until finance team have a clear vision around GP revenues
    union all
    select
        report_id,
        transaction_id,
        invoice_id,
        invoice_oid,
        contract_id,
        case
            when invoice_item_description ilike '%Platform fee%'
                or invoice_item_description ilike '%Set Up%' then 36
            when invoice_item_description ilike '%Onboarding fee%' then 45
            when invoice_item_description ilike '%Funding fee%' then 46
        end as revenue_stream_id,
        null as payment_method,
        profile_id,
        team_id,
        organization_id,
        false as is_card_transaction,
        issued_at::date as revenue_date,
        paid_at::date as sales_revenue_date,
        invoice_item_type as type,
        invoice_currency as currency,
        gp_fee_usd as amount_usd,
        gp_fee as amount_in_local_currency,
        c_fx_rate as fx_rate,
        status,
        'Regular revenue' as modification_category
    from {{ ref('rev_gp') }}
    where
        revenue_date between '2023-01-01' and '{{ max_date }}' -- dynamic calculation only from 1st of Jan'23 - Finance decision
    {% if is_incremental() %}
        and revenue_date >= '{{ processing_date }}'
    {% endif %}
#}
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
        case
            when revenue_union.revenue_stream_id = 5 and coalesce(revenue_union.team_id, prof_split.team_id) = 28804 then 7594
            when revenue_union.revenue_stream_id = 5 and coalesce(revenue_union.team_id, prof_split.team_id) = 110111 then 25710
            when revenue_union.revenue_stream_id = 5 and coalesce(revenue_union.team_id, prof_split.team_id) = 110113 then 25022
            when revenue_union.revenue_stream_id = 5 and coalesce(revenue_union.team_id, prof_split.team_id) = 110116 then 3562
            when revenue_union.revenue_stream_id = 5 and coalesce(revenue_union.team_id, prof_split.team_id) = 110293 then 9644
            when revenue_union.revenue_stream_id = 5 and coalesce(revenue_union.team_id, prof_split.team_id) = 110447 then 28893
            when revenue_union.revenue_stream_id = 5 and coalesce(revenue_union.team_id, prof_split.team_id) = 112149 then 5123
            when revenue_union.revenue_stream_id = 5 and coalesce(revenue_union.team_id, prof_split.team_id) = 112592 then 26627
            else coalesce(teams.organization_id, revenue_union.organization_id)
        end as organization_id,
        revenue_union.type as revenue_stream_type,
        revenue_union.payment_method,
        profile.created_at as profile_created_date,
        revenue_union.revenue_in_usd / coalesce(prof_split.team_count, 1) as revenue_in_usd,
        revenue_union.amount_in_local_currency / coalesce(prof_split.team_count, 1) as revenue_in_local_currency,
        revenue_union.currency,
        revenue_union.fx_rate,
        revenue_union.status,
        revenue_union.modification_category,
        case
            when manual_shift.invoice_id = revenue_union.invoice_id
                and manual_shift.revenue_stream_id = revenue_union.revenue_stream_id then true
            else false
        end as is_revenue_switched,
        {{ dbt_utils.generate_surrogate_key(
            ['revenue_union.transaction_id',
            'revenue_union.invoice_id',
            'revenue_union.contract_id',
            'revenue_union.revenue_date',
            'revenue_union.revenue_stream_id',
            'coalesce(revenue_union.team_id, prof_split.team_id)',
            'revenue_union.type',
            'revenue_union.report_id',
            'revenue_union.amount_in_local_currency']
        ) }} as revenue_key
    from
        revenue_union
        left join {{ ref('stg_deel_public__profile') }} as profile
            on profile.profile_id = revenue_union.profile_id
        left join profiles_to_split_input as prof_split
            on
                revenue_union.profile_id = prof_split.profile_id
                and revenue_union.revenue_date::date = prof_split.date
                and profile.profile_type = prof_split.profile_type
                and revenue_union.team_id is null
        left join {{ ref('stg_deel_public__teams') }} as teams
            on teams.team_id = coalesce(revenue_union.team_id, prof_split.team_id)
        left join {{ ref('stg_deel_revenue__revenues_manual_shift') }} as manual_shift
            on
                manual_shift.invoice_id = revenue_union.invoice_id
                and manual_shift.revenue_stream_id = revenue_union.revenue_stream_id

    where
        coalesce(revenue_union.profile_id, 0) != 122243 -- https://letsdeel.atlassian.net/browse/DR-1815
        and {{ filter_out_test_profile_id('revenue_union.profile_id') }} -- TODO: this should be only in one place before/after snapshot
        and {{ filter_out_test_contract_id('revenue_union.contract_id') }} -- TODO: this should be only in one place before/after snapshot
)

select *
from final
