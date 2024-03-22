view: fact_eor_payroll_hourly_report {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_eor.fact_eor_payroll_hourly_report
    -- if prod -- analytics.dbt_eor.fact_eor_payroll_hourly_report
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


#############
#---VIEWS---#
#############

view: in_previous_payroll {
  derived_table: {
    sql:
      select
        phr.hourly_report_id,
        pp."start" as "START",
        pp.eor_contract_id
      from
        dbt_eor.fact_eor_payrolls pp
        join dbt_eor.fact_eor_payroll_hourly_report phr
          on phr.payroll_id = pp.payroll_id
    ;;
  }

  dimension: hourly_report_id {
    type: number
    sql: ${TABLE}."HOURLY_REPORT_ID" ;;
  }

  dimension_group: start {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."START" ;;
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }
}
