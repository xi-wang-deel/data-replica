view: rpt_mobility_report_type_charges {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_mobility.rpt_mobility_report_type_charges
   -- if prod -- analytics.rpt_mobility.rpt_mobility_report_type_charges
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:01/30/25;;
## Updated date:01/30/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate key used as unique key made by transaction_id, invoice_id"
  }

  dimension_group: charge {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}.charge_date ;;
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}.invoice_id ;;
    description: "Identifier of the payment statement/parent invoice that is the source of this revenue"
  }

  dimension: report_type {
    type: string
    sql: ${TABLE}.report_type ;;
    description: "Hourly/Service report type describing the source of the charge"
  }

  dimension: mobility_type {
    type: string
    sql: ${TABLE}.mobility_type ;;
    description: "Type of mobility revenue"
  }

  dimension: amount_charged_usd {
    type: string
    sql: ${TABLE}.amount_charged_usd ;;
    description: "How much was the invoice for"
  }

  measure: total_amount_charged_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${amount_charged_usd} ;;
    description: "Measure for the total amount charged"
  }

#}

}
