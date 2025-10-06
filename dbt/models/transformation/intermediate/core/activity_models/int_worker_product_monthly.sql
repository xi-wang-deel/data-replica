-- int_worker_product_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with date_base as ( -- import month values for date spine
    select date_trunc(month, date) as date
    from {{ ref('int_date') }}
    where date <= current_date()
    group by 1
),

contracts as (
    select
        contract_id::text as contract_id,
        hris_profile_id
    from {{ ref('int_contracts') }}
),

contract_revenue_monthly as (
    select
        icr.reporting_month,
        coalesce(contracts.hris_profile_id::int::text, 'no_worker_attributed') as hris_profile_id_clean,
        icr.organization_id::text as organization_id,
        icr.business_unit,
        icr.primary_product_code,
        {{ dbt_utils.generate_surrogate_key(['icr.reporting_month', 'hris_profile_id_clean', 'icr.organization_id',
            'icr.business_unit', 'icr.primary_product_code']) }} as unique_key,
        count(distinct case when icr.saas_revenue_usd > 0 then icr.contract_id end) as contracts_generating_saas_revenue,
        sum(icr.saas_revenue_usd) as saas_revenue_usd,
        sum(icr.service_revenue_usd) as service_revenue_usd,
        sum(icr.revenue_usd) as revenue_usd
    from {{ ref('int_contract_revenue_monthly') }} as icr
        left join contracts
            on icr.contract_id = contracts.contract_id
    group by all
),

contract_payable_monthly as (
    select
        icp.reporting_month,
        coalesce(contracts.hris_profile_id::int::text, 'no_worker_attributed') as hris_profile_id_clean,
        icp.organization_id::text as organization_id,
        icp.business_unit,
        icp.primary_product_code,
        {{ dbt_utils.generate_surrogate_key(['icp.reporting_month', 'hris_profile_id_clean', 'icp.organization_id',
            'icp.business_unit', 'icp.primary_product_code']) }} as unique_key,
        count(distinct case when icp.is_payable = true then icp.contract_id end) as contracts_payable,
        contracts_payable > 0 as has_contracts_payable_monthly
    from {{ ref('int_contract_payable_monthly') }} as icp
        left join contracts
            on icp.contract_id = contracts.contract_id
    group by 1, 2, 3, 4, 5, 6
),

contract_active_monthly as (
    select
        date_trunc(month, date) as reporting_month,
        coalesce(hris_profile_id::int::text, 'no_worker_attributed') as hris_profile_id_clean,
        organization_id::text as organization_id,
        business_unit,
        primary_product_code,
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'hris_profile_id_clean', 'organization_id',
            'business_unit', 'primary_product_code']) }} as unique_key,
        boolor_agg(is_active_on_date) as has_contract_active
    from {{ ref('int_contract_activity_daily') }}
    group by all
),

worker_org_ranges_unioned as ( -- union all sources with min and max date -- get start and end date per org - used in date spine
    select
        hris_profile_id_clean,
        organization_id,
        business_unit,
        primary_product_code,
        min(reporting_month)::date as start_date,
        max(reporting_month)::date as end_date
    from contract_revenue_monthly
    group by all

    union all

    select
        hris_profile_id_clean,
        organization_id,
        business_unit,
        primary_product_code,
        min(reporting_month)::date as start_date,
        max(reporting_month)::date as end_date
    from contract_payable_monthly
    group by all

    union all

    select
        hris_profile_id_clean,
        organization_id,
        business_unit,
        primary_product_code,
        min(reporting_month)::date as start_date,
        max(reporting_month)::date as end_date
    from contract_active_monthly
    group by all
),

worker_org_ranges as ( -- get start and end date per org - used in date spine
    select
        hris_profile_id_clean as hris_profile_id,
        organization_id,
        business_unit,
        primary_product_code,
        min(start_date)::date as start_date,
        max(end_date)::date as end_date
    from worker_org_ranges_unioned
    group by all
),

worker_org_date_spine as ( -- create spine using start and end dates for each org
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'wor.hris_profile_id', 'wor.organization_id',
            'wor.business_unit', 'wor.primary_product_code']) }} as unique_key,
        d.date as reporting_month,
        wor.hris_profile_id,
        wor.organization_id,
        wor.business_unit,
        wor.primary_product_code
    from
        date_base as d
        inner join worker_org_ranges as wor
            on d.date::date between wor.start_date::date and wor.end_date::date
),

final as ( -- combine date spine and key revenue metrics at organization level
    select
        -- IDs
        wods.unique_key,
        wods.reporting_month,
        wods.hris_profile_id,
        wods.organization_id,

        -- Strings
        wods.business_unit,
        wods.primary_product_code,

        -- Numerics
        crm.contracts_generating_saas_revenue,
        crm.revenue_usd,
        crm.saas_revenue_usd,
        crm.service_revenue_usd,

        -- Worker activity booleans
        coalesce(cpm.has_contracts_payable_monthly, false) as has_contracts_payable_monthly,
        coalesce(cam.has_contract_active, false) as has_contract_active,
        iff(crm.revenue_usd > 0, true, false) as is_revenue_generating,
        iff(crm.saas_revenue_usd > 0, true, false) as is_saas_revenue_generating,
        iff(crm.service_revenue_usd > 0, true, false) as is_services_revenue_generating

    from
        worker_org_date_spine as wods
        left join contract_revenue_monthly as crm
            on wods.unique_key = crm.unique_key
        left join contract_payable_monthly as cpm
            on wods.unique_key = cpm.unique_key
        left join contract_active_monthly as cam
            on wods.unique_key = cam.unique_key
)

select *
from final
