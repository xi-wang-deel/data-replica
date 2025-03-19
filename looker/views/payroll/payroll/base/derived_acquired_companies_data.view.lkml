view: derived_acquired_companies_data {
    derived_table: {
          sql: with raw_astute as (
        select *
        , row_number() over (partition by portal, country_code, date_trunc('month', file_date) order by file_date desc) as rn
    from analytics.payroll.fact_astute_company_data
    ),

    agg_astute as (
    select date_trunc('month', file_date) as month
            , portal
            , country_code
            , max(cnt_entities) as count_entities
            , sum(case when rn = 1 then cnt_employees_total else null end) as count_employees
    from raw_astute
    group by all)

    , final_astute as (
    select month
            , 'PayGroup' as company_name
            , 'Astute' as subsidiary_name
            , country_code as country
            , count(distinct portal) as count_organizations
            , sum(count_entities) as count_entities
            , sum(count_employees) as count_employees
            , sum(count_employees) as count_payslips
            , null as count_cycles
    from agg_astute
    group by all)

    , final_paygroup as (
    select month
            , 'PayGroup' as company_name
            , pyg_subsidiary as subsidiary_name
            , alpha_2 as country
            , count(distinct company_group_name) as count_organizations
            , count(distinct legal_entity_name) as count_entities
            , sum(count_employees) as count_employees
            , sum(count_payslips) as count_employees
            , null as count_cycles
    from analytics.payroll.fact_paygroup_entity_data pg
        left join analytics.utils.dim_country c
            on lower(c.name) = lower(pg.legal_entity_country)

    group by all)

    , raw_payspace as (
    select *
        , row_number() over (partition by payspace_organization_id, payspace_entity_id, transaction_month order by transaction_month) rn
    from analytics.payroll.fact_payspace_entity_metrics)

    , final_payspace as (
    select date_trunc('month', transaction_month) as transaction_month
            , 'PaySpace' as company_name
            , null as subsidiary_name
            , alpha_2 as country
            , count(distinct case when is_managed_payspace = true then payspace_organization_id else null end) as count_organizations
            , count(distinct case when is_managed_payspace = true then payspace_entity_id else null end) as count_entities
            , sum(case when is_managed_payspace = true and revenue_type = 'Recurring'then employees_active else null end) as count_employees
            , sum(case when is_managed_payspace = true and revenue_type = 'Recurring'then payslips_billed else null end) as count_payslips
            , null as count_cycles
    from raw_payspace
        left join analytics.utils.dim_country c
            on c.name = raw_payspace.country
    group by all)

    ,  payslips_data as (
    select date_trunc('month', p.cycle_start_date) as month
            , pc.payroll_legal_entity_country_code as country
            , count(distinct case when p.contract_type_main = 'gp' and pc.has_embedded_payroll_enabled = false then p.payslip_id else null end) as count_gp_payslips
            , count(distinct case when p.contract_type_main = 'gp' and pc.has_embedded_payroll_enabled = true then p.payslip_id else null end) as count_usp_payslips
            , count(distinct case when p.contract_type_main = 'eor' then p.payslip_id else null end) as count_eor_payslips
            , count(distinct case when p.contract_type_main = 'peo' then p.payslip_id else null end) as count_peo_payslips
    from analytics.payroll.fact_payslips p
        left join analytics.payroll.fact_payroll_cycles pc
            on pc.payroll_event_id = p.payroll_event_external_id
    where 1=1
        and p.payslip_status = 'published'
        and month >= '2024-01-01'
    group by all
    order by 1,2

    )

    ,  cycle_data as (
    select date_trunc('month', cycle_start_date) as month
            , payroll_legal_entity_country_code as country
            , count(case when experience_type = 'GP' and has_embedded_payroll_enabled = false then payroll_event_id else null end) as count_gp_cycles
            , count(case when experience_type = 'GP' and has_embedded_payroll_enabled = true then payroll_event_id else null end) as count_usp_cycles
            , count(case when experience_type = 'EOR' then payroll_event_id else null end) as count_eor_cycles
            , count(case when experience_type = 'PEO' then payroll_event_id else null end) as count_peo_cycles
    from analytics.payroll.fact_payroll_cycles
    where 1=1
        and cycle_action_state = 'COMPLETE'
        and net_salaries > 0
    group by all
    order by 1,2

    )


    , eor_deel_data as (
    select date_trunc('month', ca.date) as month
            , 'Deel' as company_name
            , 'EOR' as subsidiary_name
            , ca.contract_country as country
            , count(distinct ca.organization_id) as count_organizations
            , count(distinct c.eor_legal_entity_id) as count_entities
            , count(distinct ca.contract_oid) as count_employees
    from analytics.core.fact_contracts_activity ca
        left join analytics.eor.dim_eor_contracts c
            on c.contract_oid = ca.contract_oid
    where 1=1
        and ca.date >= '2024-01-01'
        and ca.contract_type_main = 'eor'
        and is_active_on_date = true
    group by all)

    , peo_deel_data as (
    select date_trunc('month', ca.date) as month
            , 'Deel' as company_name
            , 'PEO' as subsidiary_name
            , ca.contract_country as country
            , count(distinct ca.organization_id) as count_organizations
            , count(distinct c.client_legal_entity_id) as count_entities
            , count(distinct ca.contract_oid) as count_employees
    from analytics.core.fact_contracts_activity ca
        left join analytics.core.dim_contracts c
            on c.contract_oid = ca.contract_oid
    where 1=1
        and ca.date >= '2024-01-01'
        and ca.contract_type_main = 'peo'
        and is_active_on_date = true
    group by all)

    , gp_deel_data as (

    select date_trunc('month', ea.activity_date) as month
            , 'Deel' as company_name
            , 'GP' as subsidiary_name
            , e.country_code as country
            , count(distinct ea.payroll_organization_id) as count_organizations
            , count(distinct ea.payroll_legal_entity_id) as count_entities
            , count(distinct ea.contract_oid) as count_employees
    from analytics.payroll.fact_gp_employments_activity ea
        left join analytics.payroll.dim_gp_entities e
            on e.payroll_legal_entity_id = ea.payroll_legal_entity_id
        left join analytics.platform.fact_admin_tags t
            on t.organization_id = e.organization_id
        left join analytics.payroll.fact_payroll_cycles pc
            on ea.payroll_event_id = pc.payroll_event_id
    where 1=1
        and (e.is_soft_gp_enabled = false or e.is_soft_gp_enabled is null)
        and (e.has_embedded_payroll_enabled = false or e.has_embedded_payroll_enabled is null)
        and month >= '2024-01-01'
        and (t.is_pay_group = false or t.is_pay_group is null)
        and pc.experience_type = 'GP'
    group by all)

    , usp_deel_data as (
    select date_trunc('month', ca.date) as month
            , 'Deel' as company_name
            , 'USP' as subsidiary_name
            , ca.contract_country as country
            , count(distinct ca.organization_id) as count_organizations
            , count(distinct c.client_legal_entity_id) as count_entities
            , count(distinct ca.contract_oid) as count_employees
    from analytics.core.fact_contracts_activity ca
        left join analytics.core.dim_contracts c
            on c.contract_oid = ca.contract_oid
    where 1=1
        and ca.date >= '2024-01-01'
        and ca.contract_type_main = 'gp'
        and ca.is_usp_embedded_contract = true
        and ca.is_active_on_date = true
    group by all)


    , eor_deel_final as (
    select eor_deel_data.month
        , eor_deel_data.company_name
        , eor_deel_data.subsidiary_name
        , eor_deel_data.country
        , eor_deel_data.count_organizations
        , eor_deel_data.count_entities
        , eor_deel_data.count_employees
        , payslips_data.count_eor_payslips as count_payslips
        , cycle_data.count_eor_cycles as count_cycles
    from eor_deel_data
        left join payslips_data
        on payslips_data.month = eor_deel_data.month and payslips_data.country = eor_deel_data.country
        left join cycle_data
        on cycle_data.month = eor_deel_data.month and cycle_data.country = eor_deel_data.country
    )

    , gp_deel_final as (
    select gp_deel_data.month
        , gp_deel_data.company_name
        , gp_deel_data.subsidiary_name
        , gp_deel_data.country
        , gp_deel_data.count_organizations
        , gp_deel_data.count_entities
        , gp_deel_data.count_employees
        , payslips_data.count_gp_payslips as count_payslips
        , cycle_data.count_gp_cycles as count_cycles
    from gp_deel_data
        left join payslips_data
        on payslips_data.month = gp_deel_data.month and payslips_data.country = gp_deel_data.country
        left join cycle_data
        on cycle_data.month = gp_deel_data.month and cycle_data.country = gp_deel_data.country
    )

    , usp_deel_final as (
    select usp_deel_data.month
        , usp_deel_data.company_name
        , usp_deel_data.subsidiary_name
        , usp_deel_data.country
        , usp_deel_data.count_organizations
        , usp_deel_data.count_entities
        , usp_deel_data.count_employees
        , payslips_data.count_usp_payslips as count_payslips
        , cycle_data.count_usp_cycles as count_cycles
    from usp_deel_data
        left join payslips_data
        on payslips_data.month = usp_deel_data.month and payslips_data.country = usp_deel_data.country
        left join cycle_data
        on cycle_data.month = usp_deel_data.month and cycle_data.country = usp_deel_data.country
    )

    , peo_deel_final as (
    select peo_deel_data.month
        , peo_deel_data.company_name
        , peo_deel_data.subsidiary_name
        , peo_deel_data.country
        , peo_deel_data.count_organizations
        , peo_deel_data.count_entities
        , peo_deel_data.count_employees
        , payslips_data.count_peo_payslips as count_payslips
        , cycle_data.count_peo_cycles as count_cycles
    from peo_deel_data
        left join payslips_data
        on payslips_data.month = peo_deel_data.month and payslips_data.country = peo_deel_data.country
        left join cycle_data
        on cycle_data.month = peo_deel_data.month and cycle_data.country = peo_deel_data.country
    )


    , union_final as (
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
    from peo_deel_final)

    select *
    from union_final
      left join analytics.utils.dim_country c
        on c.alpha_2 = union_final.country



    ;;
    }

    measure: count {
      type: count
      drill_fields: [detail*]
    }

    dimension: month {
      type: date
      sql: ${TABLE}."MONTH" ;;
    }

    dimension: company_name {
      type: string
      sql: ${TABLE}."COMPANY_NAME" ;;
    }

    dimension: subsidiary_name {
      type: string
      sql: ${TABLE}."SUBSIDIARY_NAME" ;;
    }

    dimension: country {
      type: string
      sql: ${TABLE}."COUNTRY" ;;
    }

  dimension: payroll_region {
    type: string
    sql: ${TABLE}."PAYROLL_REGION" ;;
  }

  dimension: payroll_subregion {
    type: string
    sql: ${TABLE}."PAYROLL_SUBREGION" ;;
  }

  dimension: payroll_region_tier {
    type: string
    sql: ${TABLE}."PAYROLL_REGION_TIER" ;;
  }

    measure: count_organizations {
      type: sum
      sql: ${TABLE}."COUNT_ORGANIZATIONS" ;;
    }

    measure: count_entities {
      type: sum
      sql: ${TABLE}."COUNT_ENTITIES" ;;
    }

    measure: count_employees {
      type: sum
      sql: ${TABLE}."COUNT_EMPLOYEES" ;;
    }

  measure: count_payslips {
    type: sum
    sql: ${TABLE}."COUNT_PAYSLIPS" ;;
  }

  measure: count_cycles {
    label: "Count COMPLETED Cycles"
    type: sum
    sql: ${TABLE}."COUNT_CYCLES" ;;
  }

    set: detail {
      fields: [
        month,
        company_name,
        subsidiary_name,
        country,
        count_organizations,
        count_entities,
        count_employees,
        count_cycles
      ]
    }

}
