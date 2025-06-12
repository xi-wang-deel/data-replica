-- int_organization_contracts_monthly

{{
  config(
    materialized = 'table',
    schema = 'core',
    snowflake_warehouse = 'TRANSFORMING_S',
    tags = ['daily', 'core']
  )
}}

with date_base as ( -- import month values for date spine
    select distinct date_trunc(month, date) as date
    from {{ ref('int_date') }}
    where date <= current_date()
),

-- Importing CTEs for different activity models
contracts_daily as (
    select
        * exclude organization_id,
        organization_id::text as organization_id
    from {{ ref('int_organization_contracts_daily') }}
),

active_contracts as (
    select
        * exclude organization_id,
        organization_id::numeric::text as organization_id
    from {{ ref('int_contract_activity_daily') }}
),

contracts_payable as (
    select
        * exclude organization_id,
        organization_id::numeric::text as organization_id
    from {{ ref('int_contract_payable_monthly') }}
),

active_org_ranges as ( -- Union all datasets with start and end date per object
    select
        organization_id::text as organization_id,
        business_unit,
        primary_product_code,
        min(reporting_date)::date as start_date,
        max(reporting_date)::date as end_date
    from contracts_daily
    group by all

    union all

    select
        organization_id::text as organization_id,
        business_unit,
        primary_product_code,
        min(date)::date as start_date,
        max(date)::date as end_date
    from active_contracts
    group by all

    union all

    select
        organization_id::text,
        business_unit,
        primary_product_code,
        min(reporting_month)::date as start_date,
        max(reporting_month)::date as end_date
    from contracts_payable
    group by all
),

combined_org_ranges as ( -- get start and end date per org per - used in date spine
    select
        organization_id,
        business_unit,
        primary_product_code,
        date_trunc(month, min(start_date))::date as start_date,
        date_trunc(month, max(end_date))::date as end_date
    from active_org_ranges
    group by all
),

active_org_date_spine as ( -- create spine using start and end dates for each org
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'cor.organization_id', 'cor.business_unit', 'cor.primary_product_code']) }} as unique_key,
        d.date,
        cor.organization_id,
        cor.business_unit,
        cor.primary_product_code
    from
        date_base as d
        inner join combined_org_ranges as cor
            on d.date between cor.start_date and cor.end_date
),

org_contracts_daily_aggregated_monthly as (
    select
        date_trunc(month, reporting_date) as date_c,
        coalesce(organization_id::text, 'no_organization_attributed') as organization_id_c,
        business_unit,
        primary_product_code,
        {{ dbt_utils.generate_surrogate_key(['date_c', 'organization_id_c', 'business_unit', 'primary_product_code']) }}
            as unique_key,
        sum(contracts_new) as contracts_new,
        sum(contracts_ended) as contracts_ended,
        sum(terminations_executed) as terminations_executed,
        sum(terminations_addressable_executed) as terminations_addressable_executed,
        sum(iff(primary_product_code = 'ic', contracts_active_daily, null)) as active_ic_contracts,
        sum(iff(primary_product_code = 'eor', contracts_active_daily, null)) as active_eor_contracts,
        sum(iff(primary_product_code in ('gp', 'usp'), contracts_active_daily, null)) as active_gp_contracts,
        sum(iff(primary_product_code = 'dhr', contracts_active_daily, null)) as active_hris_contracts,
        sum(iff(primary_product_code = 'peo', contracts_active_daily, null)) as active_peo_contracts,
        sum(iff(primary_product_code = 'cor', contracts_active_daily, null)) as active_shield_contracts,
        sum(contracts_active_daily_payment_frequency) as contracts_active_daily_payment_frequency,
        sum(contracts_active_weekly_payment_frequency) as contracts_active_weekly_payment_frequency,
        sum(contracts_active_semimonthly_payment_frequency) as contracts_active_semimonthly_payment_frequency,
        sum(contracts_active_monthly_payment_frequency) as contracts_active_monthly_payment_frequency,
        sum(contracts_active_other_payment_frequency) as contracts_active_other_payment_frequency,
        min(min_days_to_deactivation) as min_days_to_deactivation,
        max(max_days_to_deactivation) as max_days_to_deactivation,
        round(sum(avg_days_to_deactivation * contracts_active_daily) / nullifzero(sum(contracts_active_daily)), 2) as avg_days_to_deactivation
    from contracts_daily
    group by 1, 2, 3, 4, 5
),

org_active_contracts_monthly as ( -- aggregate and define KPIs for organization active contracts
    select
        date_trunc(month, date) as date_c,
        coalesce(organization_id::text, 'no_organization_attributed') as organization_id_c,
        business_unit,
        primary_product_code,
        {{ dbt_utils.generate_surrogate_key(['date_c', 'organization_id_c', 'business_unit', 'primary_product_code']) }}
            as unique_key,
        count(distinct iff(is_active_on_date = true, contract_id, null)) as contracts_active_monthly,
        count(distinct iff(is_active_on_date = true and is_month_last_day_or_now = 1, contract_id, null)) as contracts_active_eom,
        max(datediff('month', date_trunc('month', date), activated_at::date)) as months_since_first_active_contract_activated,
        min(datediff('month', date_trunc('month', date), activated_at::date)) as months_since_last_active_contract_activated
    from active_contracts
    group by 1, 2, 3, 4, 5
),

final as ( -- join all aggregations together and use date spine to represent all days for organization
    select
        acods.unique_key,
        acods.date as reporting_month,
        acods.organization_id,
        acods.business_unit,
        acods.primary_product_code,
        oacm.contracts_active_monthly,
        oacm.contracts_active_eom,
        oacm.months_since_first_active_contract_activated,
        oacm.months_since_last_active_contract_activated,
        ocdam.contracts_new,
        ocdam.contracts_ended,
        ocdam.terminations_executed,
        ocdam.terminations_addressable_executed,
        ocdam.active_ic_contracts,
        ocdam.active_eor_contracts,
        ocdam.active_gp_contracts,
        ocdam.active_hris_contracts,
        ocdam.active_peo_contracts,
        ocdam.active_shield_contracts,
        ocdam.contracts_active_daily_payment_frequency,
        ocdam.contracts_active_weekly_payment_frequency,
        ocdam.contracts_active_semimonthly_payment_frequency,
        ocdam.contracts_active_monthly_payment_frequency,
        ocdam.contracts_active_other_payment_frequency,
        ocdam.min_days_to_deactivation,
        ocdam.max_days_to_deactivation,
        ocdam.avg_days_to_deactivation
    from
        active_org_date_spine as acods
        left join org_active_contracts_monthly as oacm
            on acods.unique_key = oacm.unique_key
        left join org_contracts_daily_aggregated_monthly as ocdam
            on acods.unique_key = ocdam.unique_key
)

select *
from final
