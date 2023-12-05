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
),

-- Importing CTEs for different activity models
active_contracts as (
    select *
    from {{ ref('int_contracts_active_daily') }}
),

active_contract_addons as (
    select *
    from {{ ref('int_contract_addon_daily') }}
),

contract_terminations as (
    select *
    from {{ ref('int_contracts_termination_daily') }}
),

contract_migrations as (
    select *
    from {{ ref('int_contract_migrations_daily') }}
),

active_org_ranges as ( -- Union all datasets with start and end date per object
    select
        organization_id,
        min(date)::date as start_date,
        max(date)::date as end_date
    from active_contract_addons
    group by 1

    union all

    select
        organization_id,
        min(date)::date as start_date,
        max(date)::date as end_date
    from active_contracts
    group by 1

    union all

    select
        organization_id,
        min(date)::date as start_date,
        max(date)::date as end_date
    from contract_terminations
    group by 1

    union all

    select
        organization_id,
        min(date)::date as start_date,
        max(date)::date as end_date
    from contract_migrations
    group by 1
),

combined_org_ranges as ( -- get start and end date per org per - used in date spine
    select
        organization_id,
        min(start_date)::date as start_date,
        max(end_date)::date as end_date
    from active_org_ranges
    group by 1
),

active_org_date_spine as ( -- create spine using start and end dates for each org
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'cor.organization_id']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        cor.organization_id
    from
        date_base as d
        left join combined_org_ranges as cor
            on d.date between cor.start_date and cor.end_date
            -- use start and end date so that we have a record for each day in between
),

org_active_contracts_daily as ( -- aggregate and define KPIs for organization active contracts
    select
        ac.date,
        ac.organization_id,
        count(distinct ac.contract_id) as contracts_active,
        count(distinct iff(ac.contract_type_main = 'eor', ac.contract_oid, null)) as eor_contracts_active,
        count(distinct iff(ac.contract_type_group = 'milestone', ac.contract_oid, null)) as milestone_contracts_active,
        count(distinct iff(ac.contract_type_group = 'fixed', ac.contract_oid, null)) as fixed_contracts_active,
        count(distinct iff(ac.contract_type_group = 'payg', ac.contract_oid, null)) as payg_contracts_active,
        count(distinct iff(ac.contract_type_main = 'ic' and ac.is_shielded = true, ac.contract_oid, null)) as shielded_contracts_active,
        count(distinct iff(ac.contract_type_group = 'hris', ac.contract_oid, null)) as hris_contracts_active,
        count(distinct iff(ac.contract_type_group = 'gp', ac.contract_oid, null)) as gp_contracts_active,
        count(distinct iff(ac.contract_type_group = 'peo', ac.contract_oid, null)) as peo_contracts_active
    from active_contracts as ac
    group by 1, 2
),

org_terminations_daily as ( -- aggregate and define KPIs for organization terminated contracts
    select
        ct.date,
        ct.organization_id,
        count(distinct ct.termination_id) as terminations_executed,
        count(distinct iff(ct.is_addressable = true, ct.termination_id, null)) as terminations_addressable_executed
    from contract_terminations as ct
    group by 1, 2
),

org_eor_to_gp_migrations_daily as ( -- aggregate and define KPIs for organization eor contracts migrated to gp
    select
        cm.date,
        cm.organization_id,
        count(distinct cm.contract_oid) as eor_contracts_gp_migrated
    from contract_migrations as cm
    where cm.migration_type = 'eor_to_gp'
    group by 1, 2
),

org_active_contract_addons_daily as ( -- aggregate and define KPIs for organization contract add-ons
    select
        aca.date,
        aca.organization_id,
        count(distinct iff(aca.product_type = 'benefits', aca.product_id, null)) as benefits_active,
        count(distinct iff(aca.product_type = 'shield', aca.contract_id, null)) as shield_active, -- product id is not pk here for Shield
        count(distinct iff(aca.product_type = 'hofy', aca.product_id, null)) as hofy_active,
        count(distinct iff(aca.product_type = 'we_work', aca.product_id, null)) as wework_active,
        count(distinct iff(aca.product_type = 'nda', aca.product_id, null)) as nda_active,
        count(distinct iff(aca.product_type = 'background_check', aca.product_id, null)) as background_check_active
    from active_contract_addons as aca
    where aca.product_type is not null
    group by 1, 2
),

final as ( -- join all aggregations together and use date spine to represent all days for organization
    select
        acods.unique_key,
        acods.date,
        acods.organization_id,
        acods.is_month_last_day_or_now,
        oacd.contracts_active,
        oacd.eor_contracts_active,
        oacd.milestone_contracts_active,
        oacd.fixed_contracts_active,
        oacd.payg_contracts_active,
        oacd.shielded_contracts_active,
        oacd.hris_contracts_active,
        oacd.gp_contracts_active,
        oacd.peo_contracts_active,
        oacad.benefits_active,
        oacad.shield_active,
        oacad.hofy_active,
        oacad.wework_active,
        oacad.nda_active,
        oacad.background_check_active,
        otd.terminations_executed,
        otd.terminations_addressable_executed,
        oegm.eor_contracts_gp_migrated
    from
        active_org_date_spine as acods
        left join org_active_contracts_daily as oacd
            on
                acods.date::date = oacd.date::date
                and acods.organization_id = oacd.organization_id
        left join org_active_contract_addons_daily as oacad
            on
                acods.date::date = oacad.date::date
                and acods.organization_id = oacad.organization_id
        left join org_terminations_daily as otd
            on
                acods.date::date = otd.date::date
                and acods.organization_id = otd.organization_id
        left join org_eor_to_gp_migrations_daily as oegm
            on
                acods.date::date = oegm.date::date
                and acods.organization_id = oegm.organization_id
)

select *
from final
