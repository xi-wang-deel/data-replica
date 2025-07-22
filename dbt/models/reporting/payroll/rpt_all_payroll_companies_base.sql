-- rpt_all_payroll_companies_base.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
) }}

with raw_astute as (
    select
        *,
        row_number() over (partition by portal, country_code, date_trunc('month', file_date) order by file_date desc) as rn
    from {{ ref('fact_astute_company_data') }}
),

deel_internal_contracts as (
    select distinct contracts.contract_oid
    from {{ ref('dim_deelers_categorization') }} as int_deel
        left join {{ ref('dim_contracts') }} as contracts
            on int_deel.hris_profile_id = contracts.hris_profile_id
),

agg_astute as (
    select
        date_trunc('month', file_date) as month,
        portal,
        country_code,
        max(cnt_entities) as count_entities,
        sum(case when rn = 1 then cnt_employees_total end) as count_employees
    from raw_astute
    group by all
),

final_astute as (
    select
        month,
        'PayGroup' as company_name,
        'Astute' as subsidiary_name,
        country_code as country,
        false as is_sgp_insource_org,
        false as is_paygroup_org,
        count(distinct portal) as count_organizations,
        sum(count_entities) as count_entities,
        sum(count_employees) as count_employees,
        sum(count_employees) as count_payslips,
        sum(count_employees) as count_regular_payslips,
        null as count_offcycle_payslips,
        null as count_cycles,
        null as count_regular_cycles,
        null as count_offcycles
    from agg_astute
    group by all
),

final_paygroup as (
    select
        pg.month,
        'PayGroup' as company_name,
        iff(pg.pyg_subsidiary = 'Astute', 'Astute - Gsheets Source', pg.pyg_subsidiary) as subsidiary_name,
        c.alpha_2 as country,
        false as is_sgp_insource_org,
        false as is_paygroup_org,
        count(distinct pg.company_group_name) as count_organizations,
        count(distinct pg.legal_entity_name) as count_entities,
        sum(pg.count_employees) as count_employees,
        sum(pg.count_payslips) as count_payslips,
        sum(pg.count_payslips) as count_regular_payslips,
        null as count_offcycle_payslips,
        null as count_cycles,
        null as count_regular_cycles,
        null as count_offcycles
    from {{ ref('fact_paygroup_entity_data') }} as pg
        left join {{ ref('dim_country') }} as c
            on lower(c.name) = lower(pg.legal_entity_country)
    where trim(pg.month) != ''
    group by all
),

raw_payspace as (
    select
        *,
        row_number() over (partition by payspace_organization_id, payspace_entity_id, transaction_month order by transaction_month) as rn
    from {{ ref('fact_payspace_entity_metrics') }}
),

final_payspace as (
    select
        date_trunc('month', raw_payspace.transaction_month) as transaction_month,
        'PaySpace' as company_name,
        null as subsidiary_name,
        c.alpha_2 as country,
        false as is_sgp_insource_org,
        false as is_paygroup_org,
        count(distinct case when raw_payspace.is_managed_payspace = true then raw_payspace.payspace_organization_id end) as count_organizations,
        count(distinct case when raw_payspace.is_managed_payspace = true then raw_payspace.payspace_entity_id end) as count_entities,
        sum(case
            when
                raw_payspace.is_managed_payspace = true
                and raw_payspace.revenue_type = 'Recurring'
                then raw_payspace.employees_active
        end) as count_employees,
        sum(case
            when
                raw_payspace.is_managed_payspace = true
                and raw_payspace.revenue_type = 'Recurring'
                then raw_payspace.payslips_billed
        end) as count_payslips,
        sum(case
            when
                raw_payspace.is_managed_payspace = true
                and raw_payspace.revenue_type = 'Recurring'
                then raw_payspace.payslips_billed
        end) as count_regular_payslips,
        null as count_offcycle_payslips,
        null as count_cycles,
        null as count_regular_cycles,
        null as count_offcycles
    from raw_payspace
        left join {{ ref('dim_country') }} as c
            on raw_payspace.country = c.name
    group by all
),

sgp_insourced_orgs as (
    select distinct organization_id
    from {{ ref('product_admin_tags') }}
    where tag_name = 'sgp insource' --tag id 2735
),

paygroup_orgs as (
    select distinct organization_id
    from {{ ref('product_admin_tags') }}
    where tag_id in ({{ paygroup_tag_ids() }})
),

payslips_data as (
    select
        date_trunc('month', p.cycle_start_date) as month,
        pc.payroll_legal_entity_country_code as country,
        sgp.organization_id is not null as is_sgp_insource_org,
        pyg.organization_id is not null as is_paygroup_org,

        count(distinct case when p.contract_type_main = 'gp' and pc.has_embedded_payroll_enabled = false then p.payslip_id end)
            as count_gp_payslips,
        count(
            distinct case
                when p.contract_type_main = 'gp' and pc.has_embedded_payroll_enabled = false and pc.payroll_event_type = 'REGULAR' then p.payslip_id
            end
        )
            as count_gp_regular_payslips,
        count(
            distinct case
                when p.contract_type_main = 'gp' and pc.has_embedded_payroll_enabled = false and pc.payroll_event_type = 'OFFCYCLE' then p.payslip_id
            end
        )
            as count_gp_offcycle_payslips,

        count(distinct case when p.contract_type_main = 'gp' and pc.has_embedded_payroll_enabled = true then p.payslip_id end)
            as count_usp_payslips,
        count(
            distinct case
                when p.contract_type_main = 'gp' and pc.has_embedded_payroll_enabled = true and pc.payroll_event_type = 'REGULAR' then p.payslip_id
            end
        )
            as count_usp_regular_payslips,
        count(
            distinct case
                when p.contract_type_main = 'gp' and pc.has_embedded_payroll_enabled = true and pc.payroll_event_type = 'OFFCYCLE' then p.payslip_id
            end
        )
            as count_usp_offcycle_payslips,

        count(distinct case when p.contract_type_main = 'eor' then p.payslip_id end) as count_eor_payslips,
        count(distinct case when p.contract_type_main = 'eor' and pc.payroll_event_type = 'REGULAR' then p.payslip_id end)
            as count_eor_regular_payslips,
        count(distinct case when p.contract_type_main = 'eor' and pc.payroll_event_type = 'OFFCYCLE' then p.payslip_id end)
            as count_eor_offcycle_payslips,

        count(distinct case when p.contract_type_main = 'peo' then p.payslip_id end) as count_peo_payslips,
        count(distinct case when p.contract_type_main = 'peo' and pc.payroll_event_type = 'REGULAR' then p.payslip_id end)
            as count_peo_regular_payslips,
        count(distinct case when p.contract_type_main = 'peo' and pc.payroll_event_type = 'OFFCYCLE' then p.payslip_id end)
            as count_peo_offcycle_payslips
    from {{ ref('fact_payslips') }} as p
        left join {{ ref('fact_payroll_cycles') }} as pc
            on p.payroll_event_external_id = pc.payroll_event_id
        left join deel_internal_contracts as int_c
            on p.contract_oid = int_c.contract_oid
        left join sgp_insourced_orgs as sgp
            on pc.organization_id = sgp.organization_id
        left join paygroup_orgs as pyg
            on pc.organization_id = pyg.organization_id
    where
        1 = 1
        and p.payslip_status = 'published'
        and month >= '2024-01-01'
        -- filter out Deel internal employees
        and int_c.contract_oid is null
    group by all
    order by 1, 2

),

cycle_data as (
    select
        date_trunc('month', pp.cycle_start_date) as month,
        pp.payroll_legal_entity_country_code as country,
        sgp.organization_id is not null as is_sgp_insource_org,
        pyg.organization_id is not null as is_paygroup_org,

        count(
            distinct case
                when
                    pp.experience_type = 'GP' and pp.cycle_action_state = 'COMPLETE' and pp.has_embedded_payroll_enabled = false
                    then pp.payroll_event_id
            end
        ) as count_gp_cycles,

        count(
            distinct case
                when
                    pp.experience_type = 'GP' and pp.cycle_action_state = 'COMPLETE' and pp.has_embedded_payroll_enabled = false
                    and pp.payroll_event_type = 'REGULAR' then pp.payroll_event_id
            end
        ) as count_gp_regular_cycles,

        count(
            distinct case
                when
                    pp.experience_type = 'GP' and pp.cycle_action_state = 'COMPLETE' and pp.has_embedded_payroll_enabled = false
                    and pp.payroll_event_type = 'OFFCYCLE' then pp.payroll_event_id
            end
        ) as count_gp_offcycles,

        count(
            distinct case
                when
                    pp.experience_type = 'GP' and pp.cycle_action_state = 'COMPLETE' and pp.has_embedded_payroll_enabled = true
                    then pp.payroll_event_id
            end
        ) as count_usp_cycles,

        count(
            distinct case
                when
                    pp.experience_type = 'GP' and pp.cycle_action_state = 'COMPLETE' and pp.has_embedded_payroll_enabled = true
                    and pp.payroll_event_type = 'REGULAR' then pp.payroll_event_id
            end
        ) as count_usp_regular_cycles,

        count(
            distinct case
                when
                    pp.experience_type = 'GP' and pp.cycle_action_state = 'COMPLETE' and pp.has_embedded_payroll_enabled = true
                    and pp.payroll_event_type = 'OFFCYCLE' then pp.payroll_event_id
            end
        ) as count_usp_offcycles,

        count(distinct case when pp.experience_type = 'EOR' and pp.cycle_state = 'CLOSED' then pp.payroll_event_id end) as count_eor_cycles,
        count(
            distinct case
                when pp.experience_type = 'EOR' and pp.cycle_state = 'CLOSED' and pp.payroll_event_type = 'REGULAR' then pp.payroll_event_id
            end
        ) as count_eor_regular_cycles,
        count(
            distinct case
                when pp.experience_type = 'EOR' and pp.cycle_state = 'CLOSED' and pp.payroll_event_type = 'OFFCYCLE' then pp.payroll_event_id
            end
        ) as count_eor_offcycles,

        count(distinct case when pp.experience_type = 'PEO' and pp.cycle_action_state = 'COMPLETE' then pp.payroll_event_id end) as count_peo_cycles,
        count(
            distinct case
                when pp.experience_type = 'PEO' and pp.cycle_action_state = 'COMPLETE' and pp.payroll_event_type = 'REGULAR' then pp.payroll_event_id
            end
        ) as count_peo_regular_cycles,
        count(
            distinct case
                when pp.experience_type = 'PEO' and pp.cycle_action_state = 'COMPLETE' and pp.payroll_event_type = 'OFFCYCLE' then pp.payroll_event_id
            end
        ) as count_peo_offcycles

    from {{ ref('fact_payroll_processing') }} as pp
        left join deel_internal_contracts as int_c
            on pp.contract_oid = int_c.contract_oid
        left join sgp_insourced_orgs as sgp
            on pp.payroll_organization_id = sgp.organization_id
        left join paygroup_orgs as pyg
            on pp.payroll_organization_id = pyg.organization_id
    where
        1 = 1
        and pp.net_pay > 0
        -- filter out Deel internal employees
        and int_c.contract_oid is null
    group by all
    order by 1, 2

),

eor_deel_data as (
    select
        date_trunc('month', ca.date) as month,
        'Deel' as company_name,
        'EOR' as subsidiary_name,
        ca.contract_country as country,
        false as is_sgp_insource_org,
        false as is_paygroup_org,
        count(distinct ca.organization_id) as count_organizations,
        count(distinct c.eor_legal_entity_id) as count_entities,
        count(distinct ca.contract_oid) as count_employees
    from {{ ref('fact_contracts_activity') }} as ca
        left join {{ ref('dim_eor_contracts') }} as c
            on ca.contract_oid = c.contract_oid
        left join deel_internal_contracts as int_c
            on ca.contract_oid = int_c.contract_oid
    where
        1 = 1
        and ca.date >= '2024-01-01'
        and ca.contract_type_main = 'eor'
        and ca.is_active_on_date = true
        -- filter out legacy entities (Capital GES SA, GoGlobal GEO Limited) for EOR entities reporting
        and c.eor_legal_entity_id not in ('27744', '27788', '27723')
        -- filter out Deel internal employees
        and int_c.contract_oid is null
    group by all
),

peo_deel_data as (
    select
        date_trunc('month', ca.date) as month,
        'Deel' as company_name,
        'PEO' as subsidiary_name,
        ca.contract_country as country,
        false as is_sgp_insource_org,
        false as is_paygroup_org,
        count(distinct ca.organization_id) as count_organizations,
        count(distinct c.client_legal_entity_id) as count_entities,
        count(distinct ca.contract_oid) as count_employees
    from {{ ref('fact_contracts_activity') }} as ca
        left join {{ ref('dim_contracts') }} as c
            on ca.contract_oid = c.contract_oid
        left join deel_internal_contracts as int_c
            on ca.contract_oid = int_c.contract_oid
    where
        1 = 1
        and ca.date >= '2024-01-01'
        and ca.contract_type_main = 'peo'
        and ca.is_active_on_date = true
        -- filter out Deel internal employees
        and int_c.contract_oid is null
    group by all
),

gp_deel_data as (

    select
        date_trunc('month', ea.activity_date) as month,
        'Deel' as company_name,
        'GP' as subsidiary_name,
        e.country_code as country,
        sgp.organization_id is not null as is_sgp_insource_org,
        pyg.organization_id is not null as is_paygroup_org,
        count(distinct ea.payroll_organization_id) as count_organizations,
        count(distinct ea.payroll_legal_entity_id) as count_entities,
        count(distinct ea.contract_oid) as count_employees
    from {{ ref('fact_gp_employments_activity') }} as ea
        left join {{ ref('dim_gp_entities') }} as e
            on ea.payroll_legal_entity_id = e.payroll_legal_entity_id
        left join {{ ref('fact_payroll_cycles') }} as pc
            on ea.payroll_event_id = pc.payroll_event_id
        left join deel_internal_contracts as int_c
            on ea.contract_oid = int_c.contract_oid
        left join sgp_insourced_orgs as sgp
            on ea.payroll_organization_id = sgp.organization_id
        left join paygroup_orgs as pyg
            on ea.payroll_organization_id = pyg.organization_id
    where
        1 = 1
        and (e.is_soft_gp_enabled = false or e.is_soft_gp_enabled is null)
        and (e.has_embedded_payroll_enabled = false or e.has_embedded_payroll_enabled is null)
        and month >= '2024-01-01'
        and pc.experience_type = 'GP'
        -- filter out Deel internal employees
        and int_c.contract_oid is null
    group by all
),

usp_deel_data as (
    select
        date_trunc('month', ca.date) as month,
        'Deel' as company_name,
        'USP' as subsidiary_name,
        ca.contract_country as country,
        sgp.organization_id is not null as is_sgp_insource_org,
        pyg.organization_id is not null as is_paygroup_org,
        count(distinct ca.organization_id) as count_organizations,
        count(distinct c.client_legal_entity_id) as count_entities,
        count(distinct ca.contract_oid) as count_employees
    from {{ ref('fact_contracts_activity') }} as ca
        left join {{ ref('dim_contracts') }} as c
            on ca.contract_oid = c.contract_oid
        left join deel_internal_contracts as int_c
            on ca.contract_oid = int_c.contract_oid
        left join sgp_insourced_orgs as sgp
            on ca.organization_id = sgp.organization_id
        left join paygroup_orgs as pyg
            on ca.organization_id = pyg.organization_id
    where
        1 = 1
        and ca.date >= '2024-01-01'
        and ca.contract_type_main = 'gp'
        and ca.is_usp_embedded_contract = true
        and ca.is_active_on_date = true
        -- filter out Deel internal employees
        and int_c.contract_oid is null
    group by all
),


eor_deel_final as (
    select
        eor_deel_data.month,
        eor_deel_data.company_name,
        eor_deel_data.subsidiary_name,
        eor_deel_data.country,
        eor_deel_data.is_sgp_insource_org,
        eor_deel_data.is_paygroup_org,
        eor_deel_data.count_organizations,
        eor_deel_data.count_entities,
        eor_deel_data.count_employees,
        payslips_data.count_eor_payslips as count_payslips,
        payslips_data.count_eor_regular_payslips as count_regular_payslips,
        payslips_data.count_eor_offcycle_payslips as count_offcycle_payslips,
        cycle_data.count_eor_cycles as count_cycles,
        cycle_data.count_eor_regular_cycles as count_regular_cycles,
        cycle_data.count_eor_offcycles as count_offcycles
    from eor_deel_data
        left join payslips_data
            on
                eor_deel_data.month = payslips_data.month
                and eor_deel_data.country = payslips_data.country
                and eor_deel_data.is_sgp_insource_org = payslips_data.is_sgp_insource_org
                and eor_deel_data.is_paygroup_org = payslips_data.is_paygroup_org
        left join cycle_data
            on
                eor_deel_data.month = cycle_data.month
                and eor_deel_data.country = cycle_data.country
                and eor_deel_data.is_sgp_insource_org = cycle_data.is_sgp_insource_org
                and eor_deel_data.is_paygroup_org = cycle_data.is_paygroup_org
),

gp_deel_final as (
    select
        gp_deel_data.month,
        gp_deel_data.company_name,
        gp_deel_data.subsidiary_name,
        gp_deel_data.country,
        gp_deel_data.is_sgp_insource_org,
        gp_deel_data.is_paygroup_org,
        gp_deel_data.count_organizations,
        gp_deel_data.count_entities,
        gp_deel_data.count_employees,
        payslips_data.count_gp_payslips as count_payslips,
        payslips_data.count_gp_regular_payslips as count_regular_payslips,
        payslips_data.count_gp_offcycle_payslips as count_offcycle_payslips,
        cycle_data.count_gp_cycles as count_cycles,
        cycle_data.count_gp_regular_cycles as count_regular_cycles,
        cycle_data.count_gp_offcycles as count_offcycles
    from gp_deel_data
        left join payslips_data
            on
                gp_deel_data.month = payslips_data.month
                and gp_deel_data.country = payslips_data.country
                and gp_deel_data.is_sgp_insource_org = payslips_data.is_sgp_insource_org
                and gp_deel_data.is_paygroup_org = payslips_data.is_paygroup_org
        left join cycle_data
            on
                gp_deel_data.month = cycle_data.month
                and gp_deel_data.country = cycle_data.country
                and gp_deel_data.is_sgp_insource_org = cycle_data.is_sgp_insource_org
                and gp_deel_data.is_paygroup_org = cycle_data.is_paygroup_org
),

usp_deel_final as (
    select
        usp_deel_data.month,
        usp_deel_data.company_name,
        usp_deel_data.subsidiary_name,
        usp_deel_data.country,
        usp_deel_data.is_sgp_insource_org,
        usp_deel_data.is_paygroup_org,
        usp_deel_data.count_organizations,
        usp_deel_data.count_entities,
        usp_deel_data.count_employees,
        payslips_data.count_usp_payslips as count_payslips,
        payslips_data.count_usp_regular_payslips as count_regular_payslips,
        payslips_data.count_usp_offcycle_payslips as count_offcycle_payslips,
        cycle_data.count_usp_cycles as count_cycles,
        cycle_data.count_usp_regular_cycles as count_regular_cycles,
        cycle_data.count_usp_offcycles as count_offcycles
    from usp_deel_data
        left join payslips_data
            on
                usp_deel_data.month = payslips_data.month
                and usp_deel_data.country = payslips_data.country
                and usp_deel_data.is_sgp_insource_org = payslips_data.is_sgp_insource_org
                and usp_deel_data.is_paygroup_org = payslips_data.is_paygroup_org
        left join cycle_data
            on
                usp_deel_data.month = cycle_data.month
                and usp_deel_data.country = cycle_data.country
                and usp_deel_data.is_sgp_insource_org = cycle_data.is_sgp_insource_org
                and usp_deel_data.is_paygroup_org = cycle_data.is_paygroup_org
),

peo_deel_final as (
    select
        peo_deel_data.month,
        peo_deel_data.company_name,
        peo_deel_data.subsidiary_name,
        peo_deel_data.country,
        peo_deel_data.is_sgp_insource_org,
        peo_deel_data.is_paygroup_org,
        peo_deel_data.count_organizations,
        peo_deel_data.count_entities,
        peo_deel_data.count_employees,
        payslips_data.count_peo_payslips as count_payslips,
        payslips_data.count_peo_regular_payslips as count_regular_payslips,
        payslips_data.count_peo_offcycle_payslips as count_offcycle_payslips,
        cycle_data.count_peo_cycles as count_cycles,
        cycle_data.count_peo_regular_cycles as count_regular_cycles,
        cycle_data.count_peo_offcycles as count_offcycles
    from peo_deel_data
        left join payslips_data
            on
                peo_deel_data.month = payslips_data.month
                and peo_deel_data.country = payslips_data.country
                and peo_deel_data.is_sgp_insource_org = payslips_data.is_sgp_insource_org
                and peo_deel_data.is_paygroup_org = payslips_data.is_paygroup_org
        left join cycle_data
            on
                peo_deel_data.month = cycle_data.month
                and peo_deel_data.country = cycle_data.country
                and peo_deel_data.is_sgp_insource_org = cycle_data.is_sgp_insource_org
                and peo_deel_data.is_paygroup_org = cycle_data.is_paygroup_org
),

safeguard_final as (
    select
        date_trunc('month', reporting_month) as month,
        'SafeGuard' as company_name,
        null as subsidiary_name,
        legal_entity_country_code as country,
        false as is_sgp_insource_org,
        false as is_paygroup_org,
        count(distinct organization_id) as count_organizations,
        count(distinct legal_entity_id) as count_entities,
        sum(estimated_employees) as count_employees,
        sum(estimated_payslips) as count_payslips,
        sum(estimated_payslips) as count_regular_payslips,
        null as count_offcycle_payslips,
        count(distinct contract_id) as count_cycles,
        count_cycles as count_regular_cycles,
        null as count_offcycles
    from {{ ref('stg_google_sheets_deel__safeguard_payroll_cycles') }}
    where date_trunc('month', reporting_month) >= '2025-04-01'
    group by all
),


union_final as (
    select *
    from final_astute
    union all
    select *
    from final_paygroup
    union all
    select *
    from final_payspace
    union all
    select *
    from eor_deel_final
    union all
    select *
    from gp_deel_final
    union all
    select *
    from usp_deel_final
    union all
    select *
    from peo_deel_final
    union all
    select *
    from safeguard_final
)

select
    {{ dbt_utils.generate_surrogate_key(
                                        ['union_final.month',
                                        'union_final.company_name',
                                        'union_final.subsidiary_name',
                                        'union_final.country',
                                        'union_final.is_sgp_insource_org',
                                        'union_final.is_paygroup_org']
                                        ) }}
        as unique_key,
    union_final.month,
    union_final.company_name,
    union_final.subsidiary_name,
    union_final.country,
    union_final.is_sgp_insource_org,
    union_final.is_paygroup_org,
    coalesce(union_final.count_organizations, 0) as count_organizations,
    coalesce(union_final.count_entities, 0) as count_entities,
    coalesce(union_final.count_employees, 0) as count_employees,
    coalesce(union_final.count_payslips, 0) as count_payslips,
    coalesce(union_final.count_regular_payslips, 0) as count_regular_payslips,
    coalesce(union_final.count_offcycle_payslips, 0) as count_offcycle_payslips,
    coalesce(union_final.count_cycles, 0) as count_cycles,
    coalesce(union_final.count_regular_cycles, 0) as count_regular_cycles,
    coalesce(union_final.count_offcycles, 0) as count_offcycles,
    c.payroll_region,
    c.payroll_subregion,
    c.payroll_region_tier
from union_final
    left join {{ ref('dim_country') }} as c
        on union_final.country = c.alpha_2
