-- rpt_all_payroll_companies_base.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
) }}

-- the data for each product comes from Deel database and acquired company sources;
-- more information in the docs: https://docs.google.com/document/d/1tP6_wXDmrxK0SLATVcfz5oK7Cae5Lb0F-yDCb2bKTQc/edit?tab=t.0#heading=h.al8fmb21nwj0

with deel_internal_contracts as (
    select distinct contracts.contract_oid
    from {{ ref('dim_deelers_categorization') }} as int_deel
        left join {{ ref('dim_contracts') }} as contracts
            on int_deel.hris_profile_id = contracts.hris_profile_id
),

cost_per_payslip_cte as (
    select * from {{ ref('int_payroll_engines_cost_per_payslip') }}
),

/* ############################################### */
/* START of CTEs with data from acquired companies */
/* ############################################### */

-- ASTUTE data
raw_astute as (
    select
        *,
        row_number() over (partition by portal, country_code, date_trunc('month', file_date) order by file_date desc) as rn
    from {{ ref('fact_astute_company_data') }}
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

-- PAYGROUP data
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
    where
        trim(pg.month) != ''
        and pg.count_employees != '#VALUE!'
        and pg.count_payslips != '#VALUE!'
    group by all
),

-- PAYSPACE data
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

-- SAFEGUARD data
safeguard_payroll_express as (
    select
        date_trunc('month', reporting_month) as month,
        'SafeGuard' as company_name,
        'SGP PExpress' as subsidiary_name,
        legal_entity_country_code as country,
        false as is_sgp_insource_org,
        false as is_paygroup_org,
        count(distinct organization_id) as count_organizations,
        count(distinct legal_entity_id) as count_entities,
        sum(estimated_employees) as count_employees,
        sum(estimated_payslips) as count_payslips,
        sum(iff(payroll_type = 'REGULAR', estimated_payslips, 0)) as count_regular_payslips,
        sum(iff(payroll_type = 'OFFCYCLE', estimated_payslips, 0)) as count_offcycle_payslips,
        count(distinct contract_id) as count_cycles,
        count(distinct iff(payroll_type = 'REGULAR', contract_id, null)) as count_regular_cycles,
        count(distinct iff(payroll_type = 'OFFCYCLE', contract_id, null)) as count_offcycles
    from {{ ref('stg_google_sheets_deel__safeguard_payroll_cycles') }}
    where
        date_trunc('month', reporting_month) >= '2025-04-01'
        and payroll_product = 'Payroll Express'
    group by all
),

safeguard_payroll_360 as (
    select
        date_trunc('month', reporting_month) as month,
        'SafeGuard' as company_name,
        'SGP P360' as subsidiary_name,
        legal_entity_country_code as country,
        false as is_sgp_insource_org,
        false as is_paygroup_org,
        count(distinct organization_id) as count_organizations,
        count(distinct legal_entity_id) as count_entities,
        sum(estimated_employees) as count_employees,
        sum(estimated_payslips) as count_payslips,
        sum(iff(payroll_type = 'REGULAR', estimated_payslips, 0)) as count_regular_payslips,
        sum(iff(payroll_type = 'OFFCYCLE', estimated_payslips, 0)) as count_offcycle_payslips,
        count(distinct contract_id) as count_cycles,
        count(distinct iff(payroll_type = 'REGULAR', contract_id, null)) as count_regular_cycles,
        count(distinct iff(payroll_type = 'OFFCYCLE', contract_id, null)) as count_offcycles
    from {{ ref('stg_google_sheets_deel__safeguard_payroll_cycles') }}
    where
        date_trunc('month', reporting_month) >= '2025-04-01'
        and payroll_product = 'Payroll 360'
    group by all
),

/* ############################################# */
/* END of CTEs with data from acquired companies */
/* ############################################# */

/* ############################ */
/* START of CTEs with Deel data */
/* ############################ */

-- Preparing Payslip data
payslips_data as (
    select
        date_trunc('month', p.cycle_start_date) as month,
        pc.payroll_legal_entity_country_code as country,
        false as is_sgp_insource_org,
        false as is_paygroup_org,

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
        left join {{ ref('int_legal_entity') }} as le
            on pc.payroll_legal_entity_id = le.legal_entity_id
    where
        p.payslip_status = 'published'
        and month >= '2024-01-01'
        -- filter out Deel internal employees
        and int_c.contract_oid is null
        and le.is_sgp_entity = false
        and le.is_paygroup_entity = false
    group by all
),

-- Preparing Cycle data
cycle_data as (
    select
        date_trunc('month', pp.cycle_start_date) as month,
        pp.payroll_legal_entity_country_code as country,
        false as is_sgp_insource_org,
        false as is_paygroup_org,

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
        left join {{ ref('int_legal_entity') }} as le
            on pp.payroll_legal_entity_id = le.legal_entity_id
    where
        pp.net_pay > 0
        -- filter out Deel internal employees
        and int_c.contract_oid is null
        and le.is_sgp_entity = false
        and le.is_paygroup_entity = false
    group by all
),

-- DEEL EOR data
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
        left join {{ ref('int_legal_entity') }} as le
            on ca.contract_owning_legal_entity_id = le.legal_entity_id
    where
        ca.date >= '2024-01-01'
        and ca.contract_type_main = 'eor'
        and ca.is_active_on_date = true
        -- filter out legacy entities (Capital GES SA, GoGlobal GEO Limited) for EOR entities reporting
        and c.eor_legal_entity_id not in ('27744', '27788', '27723')
        -- filter out Deel internal employees
        and int_c.contract_oid is null
        and le.is_sgp_entity = false
        and le.is_paygroup_entity = false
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

-- DEEL PEO data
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
        left join {{ ref('int_legal_entity') }} as le
            on ca.contract_owning_legal_entity_id = le.legal_entity_id
    where
        ca.date >= '2024-01-01'
        and ca.contract_type_main = 'peo'
        and ca.is_active_on_date = true
        -- filter out Deel internal employees
        and int_c.contract_oid is null
        and le.is_sgp_entity = false
        and le.is_paygroup_entity = false
    group by all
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

/*
    Select records for GP, USP and Deel Safeguard based in cycle conditions
    1. closed cycles only;
    2. only selected payroll cycles;
    3. removal of Payroll Connect entities;
    4. cycles with net pay > 0;
 */
prep_gp_experience_type_data as (
    select
        date_trunc('month', pp.cycle_start_date) as month,
        pp.payroll_event_id,
        pp.payroll_organization_id,
        pp.payroll_legal_entity_id,
        pp.contract_oid,
        pp.payslip_id,
        pp.payroll_legal_entity_country_code as country,
        pp.last_payslip_status,
        pp.payroll_event_type,
        pp.has_embedded_payroll_enabled
    from {{ ref('fact_payroll_processing') }} as pp
        left join {{ ref('fact_payroll_cycles') }} as pc
            on pp.payroll_event_id = pc.payroll_event_id
        left join deel_internal_contracts as int_c
            on pp.contract_oid = int_c.contract_oid
    where
        pp.experience_type = 'GP'
        and pp.is_soft_gp_enabled = false
        and date_trunc('month', pp.cycle_start_date) >= '2024-01-01'
        and pc.first_payroll_approved_at is not null
        and pp.payroll_event_type in ('OFFCYCLE', 'PARALLEL', 'REGULAR')
        and pp.cycle_state = 'CLOSED'
        and pp.net_pay > 0
        and int_c.contract_oid is null
),

-- DEEL GP data
gp_deel_data as (
    select
        prep.month,
        'Deel' as company_name,
        'GP' as subsidiary_name,
        prep.country,
        false as is_sgp_insource_org,
        false as is_paygroup_org,
        count(distinct prep.payroll_organization_id) as count_organizations,
        count(distinct prep.payroll_legal_entity_id) as count_entities,
        count(distinct prep.contract_oid) as count_employees,
        count(distinct case when prep.last_payslip_status = 'published' then prep.payslip_id end) as count_payslips,
        count(distinct case when prep.last_payslip_status = 'published' and prep.payroll_event_type = 'REGULAR' then prep.payslip_id end)
            as count_regular_payslips,
        count(distinct case when prep.last_payslip_status = 'published' and prep.payroll_event_type = 'OFFCYCLE' then prep.payslip_id end)
            as count_offcycle_payslips,
        count(distinct prep.payroll_event_id) as count_cycles,
        count(distinct case when prep.payroll_event_type = 'REGULAR' then prep.payroll_event_id end) as count_regular_cycles,
        count(distinct case when prep.payroll_event_type = 'OFFCYCLE' then prep.payroll_event_id end) as count_offcycles
    from prep_gp_experience_type_data as prep
        left join {{ ref('int_legal_entity') }} as le
            on prep.payroll_legal_entity_id = le.legal_entity_id
    where
        prep.has_embedded_payroll_enabled = false
        and le.is_sgp_entity = false
        and le.is_paygroup_entity = false
    group by all
),

-- DEEL SGP 360 data
sgp_360_deel_data as (
    select
        prep.month,
        'Deel' as company_name,
        'SGP P360' as subsidiary_name,
        prep.country,
        true as is_sgp_insource_org,
        false as is_paygroup_org,
        count(distinct prep.payroll_organization_id) as count_organizations,
        count(distinct prep.payroll_legal_entity_id) as count_entities,
        count(distinct prep.contract_oid) as count_employees,
        count(distinct case when prep.last_payslip_status = 'published' then prep.payslip_id end) as count_payslips,
        count(distinct case when prep.last_payslip_status = 'published' and prep.payroll_event_type = 'REGULAR' then prep.payslip_id end)
            as count_regular_payslips,
        count(distinct case when prep.last_payslip_status = 'published' and prep.payroll_event_type = 'OFFCYCLE' then prep.payslip_id end)
            as count_offcycle_payslips,
        count(distinct prep.payroll_event_id) as count_cycles,
        count(distinct case when prep.payroll_event_type = 'REGULAR' then prep.payroll_event_id end) as count_regular_cycles,
        count(distinct case when prep.payroll_event_type = 'OFFCYCLE' then prep.payroll_event_id end) as count_offcycles
    from prep_gp_experience_type_data as prep
        inner join {{ ref('int_legal_entity') }} as sgp_360
            on prep.payroll_legal_entity_id = sgp_360.legal_entity_id
    where sgp_360.is_sgp_360 = true
    group by all
),

-- DEEL SGP EXPRESS data
sgp_express_deel_data as (
    select
        prep.month,
        'Deel' as company_name,
        'SGP PExpress' as subsidiary_name,
        prep.country,
        true as is_sgp_insource_org,
        false as is_paygroup_org,
        count(distinct prep.payroll_organization_id) as count_organizations,
        count(distinct prep.payroll_legal_entity_id) as count_entities,
        count(distinct prep.contract_oid) as count_employees,
        count(distinct case when prep.last_payslip_status = 'published' then prep.payslip_id end) as count_payslips,
        count(distinct case when prep.last_payslip_status = 'published' and prep.payroll_event_type = 'REGULAR' then prep.payslip_id end)
            as count_regular_payslips,
        count(distinct case when prep.last_payslip_status = 'published' and prep.payroll_event_type = 'OFFCYCLE' then prep.payslip_id end)
            as count_offcycle_payslips,
        count(distinct prep.payroll_event_id) as count_cycles,
        count(distinct case when prep.payroll_event_type = 'REGULAR' then prep.payroll_event_id end) as count_regular_cycles,
        count(distinct case when prep.payroll_event_type = 'OFFCYCLE' then prep.payroll_event_id end) as count_offcycles
    from prep_gp_experience_type_data as prep
        inner join {{ ref('int_legal_entity') }} as sgp_express
            on prep.payroll_legal_entity_id = sgp_express.legal_entity_id
    where sgp_express.is_sgp_express = true
    group by all
),

-- DEEL USP data
usp_deel_data as (
    select
        month,
        'Deel' as company_name,
        'USP' as subsidiary_name,
        country,
        false as is_sgp_insource_org,
        false as is_paygroup_org,
        count(distinct payroll_organization_id) as count_organizations,
        count(distinct payroll_legal_entity_id) as count_entities,
        count(distinct contract_oid) as count_employees,
        count(distinct case when last_payslip_status = 'published' then payslip_id end) as count_payslips,
        count(distinct case when last_payslip_status = 'published' and payroll_event_type = 'REGULAR' then payslip_id end)
            as count_regular_payslips,
        count(distinct case when last_payslip_status = 'published' and payroll_event_type = 'OFFCYCLE' then payslip_id end)
            as count_offcycle_payslips,
        count(distinct payroll_event_id) as count_cycles,
        count(distinct case when payroll_event_type = 'REGULAR' then payroll_event_id end) as count_regular_cycles,
        count(distinct case when payroll_event_type = 'OFFCYCLE' then payroll_event_id end) as count_offcycles
    from prep_gp_experience_type_data
    where has_embedded_payroll_enabled = true
    group by all
),

/* ########################## */
/* END of CTEs with Deel data */
/* ########################## */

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
    from gp_deel_data
    union all
    select *
    from usp_deel_data
    union all
    select *
    from peo_deel_final
    union all
    select *
    from safeguard_payroll_express
    union all
    select *
    from safeguard_payroll_360
    union all
    select *
    from sgp_360_deel_data
    union all
    select *
    from sgp_express_deel_data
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
    coalesce(cost.payroll_engine_cost_per_payslip, 0) as payroll_engine_cost_per_payslip,
    c.payroll_region,
    c.payroll_subregion,
    c.payroll_region_tier

from union_final
    left join {{ ref('dim_country') }} as c
        on union_final.country = c.alpha_2
    left join cost_per_payslip_cte as cost
        on
            union_final.country = cost.country_code
            and union_final.company_name = cost.company_name
            and union_final.month between cost.month_from and cost.month_to
