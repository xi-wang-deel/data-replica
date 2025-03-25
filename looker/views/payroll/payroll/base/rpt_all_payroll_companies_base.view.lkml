view: rpt_all_payroll_companies_base {
    sql_table_name:
  -- if dev -- dev_analytics.rpt_payroll.rpt_all_payroll_companies_base
  -- if prod -- analytics.rpt_payroll.rpt_all_payroll_companies_base
  ;;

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
