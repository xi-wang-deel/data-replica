view: fact_eor_payroll_hourly_report {
  sql_table_name: "DBT_EOR"."FACT_EOR_PAYROLL_HOURLY_REPORT"
    ;;

  dimension: hourly_report_id {
    type: number
    sql: ${TABLE}."HOURLY_REPORT_ID" ;;
  }

  dimension: payroll_id {
    type: number
    sql: ${TABLE}."PAYROLL_ID" ;;
  }

  ################
  #---MEASURES---#
  ################

  measure: count {
    type: count
    drill_fields: []
  }
}
