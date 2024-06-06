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
    select *
    from {{ ref('int_all_contracts_activity') }}
),

active_contract_addons as (
    select *
    from {{ ref('int_contract_addon_daily') }}
),

active_org_ranges as ( -- Union all datasets with start and end date per object
    select
        organization_id,
        business_unit,
        primary_product_code,
        min(date)::date as start_date,
        max(date)::date as end_date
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
        {{ dbt_utils.generate_surrogate_key(['d.date', 'cor.organization_id', 'cor.business_unit', 'cor.primary_product_code']) }} as unique_key,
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
        ac.date,
        ac.organization_id,
        ac.business_unit,
        ac.primary_product_code,
        count(distinct iff(ac.is_active = true, ac.contract_id, null)) as contracts_active,
        count(distinct iff(ac.is_active = true and ac.is_new = true, ac.contract_id, null)) as contracts_new,
        count(distinct iff(ac.is_terminated = true, ac.contract_id, null)) as terminations_executed,
        count(distinct iff(ac.is_termination_addressable = true, ac.contract_id, null)) as terminations_addressable_executed
    from active_contracts as ac
    group by 1, 2, 3, 4
),

org_active_contract_addons_daily as ( -- aggregate and define KPIs for organization contract add-ons
    select
        aca.date,
        aca.organization_id,
        aca.business_unit,
        aca.primary_product_code,
        count(distinct aca.product_id) as addons_active -- does this work for shield?
    from active_contract_addons as aca
    where aca.product_type is not null
    group by 1, 2, 3, 4
),

final as ( -- join all aggregations together and use date spine to represent all days for organization
    select
        acods.unique_key,
        acods.date,
        coalesce(acods.organization_id::int::text, 'no_organization_attributed') as organization_id,
        acods.is_month_last_day_or_now,
        acods.business_unit,
        acods.primary_product_code,
        oacd.contracts_active,
        oacd.contracts_new,
        oacad.addons_active,
        oacd.terminations_executed,
        oacd.terminations_addressable_executed
    from
        active_org_date_spine as acods
        left join org_active_contracts_daily as oacd
            on
                acods.date::date = oacd.date::date
                and acods.organization_id = oacd.organization_id
                and acods.business_unit = oacd.business_unit
                and acods.primary_product_code = oacd.primary_product_code
        left join org_active_contract_addons_daily as oacad
            on
                acods.date::date = oacad.date::date
                and acods.organization_id = oacad.organization_id
                and acods.business_unit = oacad.business_unit
                and acods.primary_product_code = oacad.primary_product_code
)

select *
from final
