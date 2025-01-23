view: fact_peo_payslip_generation_requests {
  sql_table_name:
   -- if dev -- dev_analytics.peo.fact_peo_payslip_generation_requests
   -- if prod -- analytics.peo.fact_peo_payslip_generation_requests
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:01/14/25;;
## Updated date:01/14/25;;
## Description:'This table contains data for PEO Payslip requests';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payslip_generation_request_id {
    type: number
    sql: ${TABLE}.payslip_generation_request_id ;;
    description: "Unique identifier of payslip generation request"
  }

  dimension: peo_contract_id {
    type: number
    sql: ${TABLE}.peo_contract_id ;;
    description: "Unique identifier of PEO Contract ID (Use PEO Contracts table to obtain Deel Contract ID)"
  }

  dimension: payroll_event_id {
    type: string
    sql: ${TABLE}.payroll_event_id ;;
    description: "Reference to payroll event table"
  }

  dimension: payroll_package_id {
    type: number
    sql: ${TABLE}.payroll_package_id ;;
    description: "Reference to payroll package table"
  }

  dimension: voucher_id {
    type: string
    sql: ${TABLE}.voucher_id ;;
    description: "Voucher ID from Prism to get employee payslip"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Status of payslip generation request"
  }

  dimension: reason {
    type: string
    sql: ${TABLE}.reason ;;
    description: "Reason for failing to generate payslip"
  }

  dimension: deel_file {
    type: string
    sql: ${TABLE}.deel_file ;;
    description: "File key of the payslip in Deel"
  }

  dimension: retry_count {
    type: number
    sql: ${TABLE}.retry_count ;;
    description: "Number of retry attempts for the request"
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Date of the record creation"
  }

  dimension_group: updated_at {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Date of last update"
  }

#}

}
