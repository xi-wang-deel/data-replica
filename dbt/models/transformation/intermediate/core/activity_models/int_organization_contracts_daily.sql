-- int_organization_contracts_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with date_base as ( -- import date values for date spine
    select
        date,
        is_month_last_day_or_now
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

active_org_ranges as ( -- Union all datasets with start and end date per object
    select
        organization_id,
        business_unit,
        primary_product_code,
        min(reporting_date)::date as start_date,
        max(reporting_date)::date as end_date
    from active_contract_addons
    group by all

    union all

    select
        organization_id,
        business_unit,
        primary_product_code,
        min(date)::date as start_date,
        max(date)::date as end_date
    from active_contracts
    group by all
),

combined_org_ranges as ( -- get start and end date per org per - used in date spine
    select
        organization_id,
        business_unit,
        primary_product_code,
        min(start_date)::date as start_date,
        max(end_date)::date as end_date
    from active_org_ranges
    group by all
),

active_org_date_spine as ( -- create spine using start and end dates for each org
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'cor.organization_id', 'cor.business_unit', 'cor.primary_product_code']) }}
            as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        cor.organization_id,
        cor.business_unit,
        cor.primary_product_code
    from
        date_base as d
        inner join combined_org_ranges as cor
            on d.date between cor.start_date and cor.end_date
),

org_active_contracts_daily as ( -- aggregate and define KPIs for organization active contracts
    select
        {{ dbt_utils.generate_surrogate_key(['date', 'organization_id', 'business_unit', 'primary_product_code']) }}
            as unique_key,
        date,
        organization_id,
        business_unit,
        primary_product_code,
        count(distinct iff(is_active = true, contract_id, null)) as contracts_active_daily,
        count(distinct iff(is_active = true and is_new = true, contract_id, null)) as contracts_new_daily,
        count(distinct iff(is_last_day_of_work = true, contract_id, null)) as contracts_ended,
        count(distinct iff(is_terminated = true, contract_id, null)) as terminations_executed,
        count(distinct iff(is_termination_addressable = true, contract_id, null)) as terminations_addressable_executed
    from active_contracts
    group by 1, 2, 3, 4, 5
),

org_active_contract_addons_daily as ( -- aggregate and define KPIs for organization contract add-ons
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id', 'business_unit', 'primary_product_code']) }}
            as unique_key,
        reporting_date,
        organization_id,
        business_unit,
        primary_product_code,
        count(distinct product_id) as contract_addons_active_daily -- does this work for shield?
    from active_contract_addons
    where product_type is not null
    group by 1, 2, 3, 4, 5
),

final as ( -- join all aggregations together and use date spine to represent all days for organization
    select
        acods.unique_key,
        acods.date as reporting_date,
        coalesce(acods.organization_id, 'no_organization_attributed') as organization_id,
        acods.is_month_last_day_or_now,
        acods.business_unit,
        acods.primary_product_code,
        oacd.contracts_active_daily,
        oacd.contracts_new_daily,
        oacd.contracts_ended,
        oacad.contract_addons_active_daily,
        oacd.terminations_executed,
        oacd.terminations_addressable_executed
    from
        active_org_date_spine as acods
        left join org_active_contracts_daily as oacd
            on acods.unique_key = oacd.unique_key
        left join org_active_contract_addons_daily as oacad
            on acods.unique_key = oacad.unique_key
)

select *
from final
