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

  dimension: is_sgp_insource_org {
    type: yesno
    description: "TRUE to identify metrics related to organization with SGP Insource tag name in admin"
    sql: ${TABLE}.is_sgp_insource_org ;;
  }

  dimension: is_paygroup_org {
    type: yesno
    description: "TRUE to identify metrics related to organization with Pay Group tags in admin"
    sql: ${TABLE}.is_paygroup_org ;;
  }

  dimension: count_regular_payslips_raw {
      type: number
      sql: ${TABLE}.count_regular_payslips ;;
      hidden: yes
  }

    dimension: payroll_engine_cost_per_payslip {
    type: number
    sql: ${TABLE}."PAYROLL_ENGINE_COST_PER_PAYSLIP" ;;
    description: "Cost per payslip for the payroll engine, sourced from google sheets ingest model."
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

  measure: count_regular_payslips {
    type: sum
    sql: ${TABLE}.count_regular_payslips ;;
  }

  measure: count_offcycle_payslips {
    type: sum
    sql: ${TABLE}.count_offcycle_payslips ;;
  }

  measure: count_cycles {
    label: "Count COMPLETED Cycles"
    type: sum
    sql: ${TABLE}."COUNT_CYCLES" ;;
  }

  measure: count_regular_cycles {
    label: "Count COMPLETED REGULAR Cycles"
    type: sum
    sql: ${TABLE}.count_regular_cycles ;;
  }

  measure: count_offcycles {
    label: "Count COMPLETED OFF Cycles"
    type: sum
    sql: ${TABLE}.count_offcycles ;;
  }

    measure: total_payroll_engine_cost {
      type: sum
      sql: ${count_regular_payslips_raw} * ${payroll_engine_cost_per_payslip} ;;
      value_format: "\"$\"#,##0"
      description: "Total estimated Payroll Engine costs"
      drill_fields: [detail*]
    }

    set: detail {
      fields: [
        month,
        company_name,
        subsidiary_name,
        country,
        payroll_engine_cost_per_payslip,
        count_organizations,
        count_entities,
        count_employees,
        count_cycles
      ]
    }

}
