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
    where date between '2018-11-14' and current_date()
),

distinct_business_unit as ( -- get all revenues records
    select distinct business_unit
    from {{ ref('business_unit_revenue_mapping') }}
),

-- Importing CTEs for different activity models
active_contracts as (
    select *
    from {{ ref('int_contract_active_daily') }}
),

active_contract_addons as (
    select *
    from {{ ref('int_contract_addon_daily') }}
),

contract_metrics as (
    select *
    from {{ ref('int_organization_contracts_daily') }}
),

active_org_ranges as ( -- Union all datasets with start and end date per object
    select
        organization_id::text as organization_id,
        min(date)::date as start_date,
        max(date)::date as end_date
    from active_contracts
    group by 1

    union all

    select
        organization_id::text,
        min(date)::date as start_date,
        max(date)::date as end_date
    from active_contract_addons
    group by 1

    union all

    select
        organization_id,
        min(date)::date as start_date,
        max(date)::date as end_date
    from contract_metrics
    group by 1
),

combined_org_ranges as ( -- get start and end date per org per - used in date spine
    select
        organization_id,
        date_trunc(month, min(start_date))::date as start_date,
        date_trunc(month, max(end_date))::date as end_date
    from active_org_ranges
    group by 1
),

active_org_date_spine as ( -- create spine using start and end dates for each org
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'cor.organization_id', 'dbu.business_unit']) }} as unique_key,
        d.date,
        cor.organization_id,
        dbu.business_unit
    from
        date_base as d
        left join combined_org_ranges as cor
            on d.date between cor.start_date and cor.end_date
            -- use start and end date so that we have a record for each day in between
        left join distinct_business_unit as dbu
),

org_active_contracts_monthly as ( -- aggregate and define KPIs for organization active contracts
    select
        date_trunc(month, ac.date) as date,
        coalesce(ac.organization_id::int::text, 'no_organization_attributed') as organization_id,
        ac.business_unit,
        count(distinct ac.contract_id) as contracts_active
    from active_contracts as ac
    group by 1, 2, 3
),

org_active_contract_addons_monthly as ( -- aggregate and define KPIs for organization contract add-ons
    select
        date_trunc(month, aca.date) as date,
        coalesce(aca.organization_id::int::text, 'no_organization_attributed') as organization_id,
        aca.business_unit,
        count(distinct aca.product_id) as addons_active -- does this work for shield?
    from active_contract_addons as aca
    where aca.product_type is not null
    group by 1, 2, 3
),

org_contract_metrics_monthly as (
    select
        date_trunc(month, cm.date) as date,
        cm.organization_id,
        cm.business_unit,
        sum(cm.terminations_executed) as terminations_executed,
        sum(cm.terminations_addressable_executed) as terminations_addressable_executed,
        sum(cm.eor_contracts_gp_migrated) as eor_contracts_gp_migrated
    from contract_metrics as cm
    group by 1, 2, 3
),

final as ( -- join all aggregations together and use date spine to represent all days for organization
    select
        acods.unique_key,
        acods.date,
        acods.organization_id,
        acods.business_unit,
        oacm.contracts_active,
        oacam.addons_active,
        ocm.terminations_executed,
        ocm.terminations_addressable_executed,
        ocm.eor_contracts_gp_migrated
    from
        active_org_date_spine as acods
        left join org_active_contracts_monthly as oacm
            on
                acods.date::date = oacm.date::date
                and acods.organization_id = oacm.organization_id
                and acods.business_unit = oacm.business_unit
        left join org_active_contract_addons_monthly as oacam
            on
                acods.date::date = oacam.date::date
                and acods.organization_id = oacam.organization_id
                and acods.business_unit = oacam.business_unit
        left join org_contract_metrics_monthly as ocm
            on
                acods.date::date = ocm.date::date
                and acods.organization_id = ocm.organization_id
                and acods.business_unit = ocm.business_unit
)

select *
from final
