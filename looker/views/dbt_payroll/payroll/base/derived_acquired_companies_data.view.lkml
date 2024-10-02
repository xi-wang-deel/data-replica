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
    from agg_astute
    group by all)

    , final_paygroup as (
    select month
            , 'PayGroup' as company_name
            , pyg_subsidiary as subsidiary_name
            , alpha_2 as country
            , count(distinct company_group_name) as count_organizations
            , count(distinct legal_entity_name) as count_entities
            , sum(case when count_employees::string = '183+11' then 194
                        when count_employees::string = '185+11' then 196
                        when count_employees::string = '186+11' then 197
                        when count_employees::string = '105+2' then 107
                        when count_employees::string = '105 + 2' then 107
                        when count_employees::string = '107 + 2' then 109
                        when count_employees::string = '106 + 2' then 108
                        when count_employees::string = '15+5' then 20
                        when count_employees::string = '108+2' then 110
                        when count_employees::string = '109 + 2' then 111
                        when count_employees::string = '108 + 2' then 110 else count_employees end) as count_employees
    from analytics.payroll.fact_paygroup_entity_data pg
        left join analytics.utils.dim_country c
            on lower(c.name) = lower(pg.legal_entity_country)

    group by all)

    , raw_payspace as (
    select *
        , row_number() over (partition by payspace_organization_id, payspace_entity_id, transaction_month order by transaction_month) rn
    from analytics.payroll.fact_payspace_entity_metrics)

    , final_payspace as (
    select transaction_month
            , 'PaySpace' as company_name
            , null as subsidiary_name
            , alpha_2 as country
            , count(distinct case when is_managed_payspace = true then payspace_organization_id else null end) as count_organizations
            , count(distinct case when is_managed_payspace = true then payspace_entity_id else null end) as count_entities
            , sum(case when is_managed_payspace = true and revenue_type = 'Recurring'then employees_active else null end) as count_employees
    from raw_payspace
        left join analytics.utils.dim_country c
            on c.name = raw_payspace.country
    group by all)


    select *
    from final_astute
    union all
    select *
    from final_paygroup
    union all
    select *
    from final_payspace  ;;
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

    set: detail {
      fields: [
        month,
        company_name,
        subsidiary_name,
        country,
        count_organizations,
        count_entities,
        count_employees
      ]
    }

}
