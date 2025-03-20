-- int_pdh_daily_organization_spine.sql

{{ config(
    materialized = 'incremental',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['core', 'product_data_hub'],
    incremental_strategy='delete+insert',
    on_schema_change = 'sync_all_columns',
    transient = false,
    cluster_by=['reporting_date'],
) }}

with daily_organization_spine as (
    select
        reporting_date,
        organization_id
    from {{ ref('int_organization_spine_daily') }}
    where
        organization_id != 'no_organization_attributed'
    {% if is_incremental() %} --noqa
        and reporting_date >= (select coalesce(max(reporting_date), '2015-01-01') from {{ this }}) --noqa
    {% endif %} --noqa
),

active_contract_counts as (
    select
        ac.reporting_date as reporting_date,
        ac.organization_id::string as organization_id,

        -- contracts
        sum(ac.contracts_active_daily) as total_contracts_active,
        sum(iff(ac.primary_product_code in ('gp', 'usp'), ac.contracts_active_daily, 0)) as gp_contracts_active,
        sum(iff(ac.primary_product_code = 'eor', ac.contracts_active_daily, 0)) as eor_contracts_active,
        sum(iff(ac.primary_product_code in ('ic', 'shd'), ac.contracts_active_daily, 0)) as ic_contracts_active,
        sum(iff(ac.primary_product_code = 'shd', ac.contracts_active_daily, 0)) as ic_shielded_contracts_active,
        sum(iff(ac.primary_product_code = 'peo', ac.contracts_active_daily, 0)) as peo_contracts_active,

        -- profiles
        sum(ac.hris_profiles_with_contract_active) as hris_profiles_with_contract_active,
        sum(ac.profiles_with_contract_active) as profiles_with_contract_active,
        sum(iff(ac.primary_product_code = 'ic', ac.hris_profiles_with_contract_active, 0)) as hris_profiles_with_ic_contracts_active,
        sum(iff(ac.primary_product_code = 'eor', ac.hris_profiles_with_contract_active, 0)) as hris_profiles_with_eor_contracts_active

    from {{ ref('int_organization_contracts_daily') }} as ac
    where
        ac.organization_id::string != 'no_organization_attributed'
        and exists (select 1 from daily_organization_spine as dos where ac.reporting_date = dos.reporting_date)
    group by 1, 2
),

contracts_additional_aggregates as (
    select
        cad.date as reporting_date,
        coalesce(cad.organization_id::numeric::text, 'no_organization_attributed') as organization_id,

        count(iff(
            cad.primary_product_code = 'eor' and cad.is_hourly_compensation and cad.is_active_on_date,
            cad.contract_id, null
        ) = true) as eor_hourly_contracts_active,
        count(iff(
            cad.primary_product_code = 'eor' and cad.has_mobility_revenue and cad.is_active_on_date = true,
            cad.contract_id, null
        )) as eor_mobility_contracts_active,
        count(iff(cad.contract_type_main = 'hris' and cad.is_active_on_date = true, cad.contract_id, null)) as hris_contracts_active,
        count(iff(cad.contract_type_main = 'cmod' and cad.is_active_on_date = true, cad.contract_id, null)) as cmod_contracts_active,
        count(iff(cad.primary_product_code = 'ic' and cad.ic_is_eligible_for_advance_on_date = true, cad.worker_profile_id, null))
            as contractors_eligible_for_deel_advance

    from {{ ref('int_contract_activity_daily') }} as cad
    where
        cad.organization_id::string != 'no_organization_attributed'
        and exists (select 1 from daily_organization_spine as dos where cad.date = dos.reporting_date)
    group by 1, 2
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['dos.reporting_date', 'dos.organization_id']) }} as unique_key,
        dos.reporting_date,
        dos.organization_id,
        acc.organization_id is not null as had_ever_had_active_contracts,
        acc.total_contracts_active,
        acc.gp_contracts_active,
        acc.eor_contracts_active,
        acc.ic_contracts_active,
        acc.ic_shielded_contracts_active,
        acc.peo_contracts_active,
        acc.hris_profiles_with_contract_active,
        acc.profiles_with_contract_active,
        acc.hris_profiles_with_ic_contracts_active,
        acc.hris_profiles_with_eor_contracts_active,
        caa.eor_hourly_contracts_active,
        caa.eor_mobility_contracts_active,
        caa.hris_contracts_active,
        caa.cmod_contracts_active,
        caa.contractors_eligible_for_deel_advance
    from daily_organization_spine as dos
        left join active_contract_counts as acc
            on dos.reporting_date = acc.reporting_date and dos.organization_id = acc.organization_id
        left join contracts_additional_aggregates as caa
            on dos.reporting_date = caa.reporting_date and dos.organization_id = caa.organization_id

)

select *
from final
