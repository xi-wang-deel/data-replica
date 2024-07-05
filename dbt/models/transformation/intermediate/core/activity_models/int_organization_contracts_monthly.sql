-- int_organization_contracts_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with date_base as ( -- import month values for date spine
    select distinct date_trunc(month, date) as date
    from {{ ref('dim_date') }}
    where date <= current_date()
),

-- Importing CTEs for different activity models
active_contracts as (
    select
        * exclude organization_id,
        organization_id::numeric::text as organization_id
    from {{ ref('int_all_contracts_activity') }}
),

active_contract_addons as (
    select
        * exclude organization_id,
        organization_id::numeric::text as organization_id
    from {{ ref('int_contract_addon_daily') }}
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
        min(date)::date as start_date,
        max(date)::date as end_date
    from active_contracts
    group by all

    union all

    select
        organization_id::text,
        business_unit,
        primary_product_code,
        min(reporting_date)::date as start_date,
        max(reporting_date)::date as end_date
    from active_contract_addons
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

org_active_contracts_monthly as ( -- aggregate and define KPIs for organization active contracts
    select
        date_trunc(month, date) as date_c,
        coalesce(organization_id::int::text, 'no_organization_attributed') as organization_id_c,
        business_unit,
        primary_product_code,
        {{ dbt_utils.generate_surrogate_key(['date_c', 'organization_id_c', 'business_unit', 'primary_product_code']) }}
            as unique_key,
        count(distinct iff(is_active = true, contract_id, null)) as contracts_active_monthly,
        count(distinct iff(is_active = true and is_new = true, contract_id, null)) as contracts_new_monthly,
        count(distinct iff(is_last_day_of_work = true, contract_id, null)) as contracts_ended,
        count(distinct iff(is_terminated = true, contract_id, null)) as terminations_executed,
        count(distinct iff(is_termination_addressable = true, contract_id, null)) as terminations_addressable_executed
    from active_contracts
    group by 1, 2, 3, 4, 5
),

org_active_contract_addons_monthly as ( -- aggregate and define KPIs for organization contract add-ons
    select
        date_trunc(month, reporting_date) as date_c,
        coalesce(organization_id::int::text, 'no_organization_attributed') as organization_id_c,
        business_unit,
        primary_product_code,
        {{ dbt_utils.generate_surrogate_key(['date_c', 'organization_id_c', 'business_unit', 'primary_product_code']) }}
            as unique_key,
        count(distinct product_id) as contract_addons_active_monthly -- does this work for shield?
    from active_contract_addons
    where product_type is not null
    group by 1, 2, 3, 4, 5
),

org_contracts_payable_monthly as ( -- aggregate and define KPIs for organization contracts payable
    select
        issued_month::date as date_c,
        organization_id::text as organization_id_c,
        business_unit::text as business_unit_c,
        primary_product_code::text as primary_product_code_c,
        {{ dbt_utils.generate_surrogate_key(['date_c', 'organization_id_c', 'business_unit_c', 'primary_product_code_C']) }}
            as unique_key,
        count(distinct contract_id) as contracts_payable_monthly,
        contracts_payable_monthly > 0 as is_organization_payable_monthly
    from contracts_payable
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
        oacm.contracts_new_monthly,
        oacm.contracts_ended,
        oacam.contract_addons_active_monthly,
        oacm.terminations_executed,
        oacm.terminations_addressable_executed,
        ocmp.contracts_payable_monthly,
        ocmp.is_organization_payable_monthly
    from
        active_org_date_spine as acods
        left join org_active_contracts_monthly as oacm
            on acods.unique_key = oacm.unique_key
        left join org_active_contract_addons_monthly as oacam
            on acods.unique_key = oacam.unique_key
        left join org_contracts_payable_monthly as ocmp
            on acods.unique_key = ocmp.unique_key
)

select *
from final
