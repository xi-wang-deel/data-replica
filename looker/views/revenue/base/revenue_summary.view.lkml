view: revenue_summary {
  sql_table_name:
    -- if dev -- dev_analytics.revenue.revenue_summary
    -- if prod -- analytics.revenue.revenue_summary
    ;;

  ##################
  #---VIEW ADMIN---#
  ##################

  ## Owner: Thomas Chan
  ## Created date: 2024-02-22
  ## Updated date: 2024-02-22
  ## Description: View to compare actual revenues and revenue targets, by month and revenue stream.

  ############
  #---SETS---#
  ############

  #{
  #}

  ##################
  #---DIMENSIONS---#
  ##################

  #{
  dimension: primary_key {
    primary_key: yes
    hidden:  yes
    sql: ${TABLE}.unique_key ;;
  }

  dimension: actual_revenue {
    type: number
    sql: ${TABLE}."ACTUAL_REVENUE" ;;
    description: "Revenue during the period, based on Finance Recognition Date."
    hidden: yes
  }

  dimension: bod_target_revenue {
    type: number
    sql: ${TABLE}."BOD_TARGET_REVENUE" ;;
    description: "Revenue target set by Board of Directors."
    hidden: yes
  }

  dimension: eom_projected_revenue {
    type: number
    sql: ${TABLE}."EOM_PROJECTED_REVENUE" ;;
    description: "Simple formula for projecting current month revenues."
    hidden: yes
  }

  dimension: internal_target_revenue {
    type: number
    sql: ${TABLE}."INTERNAL_TARGET_REVENUE" ;;
    description: "Revenue target set by Business Controls."
    hidden: yes
  }

  dimension: is_current_month {
    type: number
    sql: ${TABLE}."IS_CURRENT_MONTH" ;;
    description: "Flag for current month."
  }

  dimension: business_unit {
    type: string
    sql: ${TABLE}.business_unit ;;
    description: "Business Unit of the revenue stream."
  }

  dimension: revenue_stream_id {
    type: number
    sql: ${TABLE}.revenue_stream_id ;;
    description: "Revenue Stream ID."
  }

  dimension: new_revenue_stream {
    type: string
    sql: ${TABLE}.new_revenue_stream ;;
    description: "New naming of revenue stream."
  }

  dimension: is_recurring {
    type: yesno
    sql: ${TABLE}.is_recurring ;;
    description: "True if the revenue stream is recurring."
  }

  dimension: is_saas {
    type: yesno
    sql: ${TABLE}.is_saas ;;
    description: "True if the revenue stream is SaaS Subscription."
  }

  dimension_group: reporting {
    type: time
    timeframes: [month, quarter, year]
    sql: ${TABLE}.reporting_month;;
    description: "Reporting period of the revenue or target. Minimum period is month."
  }

  dimension: revenue_stream {
    type: string
    sql: ${TABLE}."REVENUE_STREAM" ;;
    description: "Name of revenue stream."
  }



  #}


  ##################
  #--- MEASURES ---#
  ##################

  #{
  measure: sum_actual_revenue {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${actual_revenue} ;;
    description: "Actual Revenue in USD during the period, based on Finance Recognition Date."
  }

  measure: sum_bod_target_revenue {
    label: "Sum BoD Target Revenue"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${bod_target_revenue} ;;
    description: "Revenue target in USD set by Board of Directors."
  }

  measure: sum_eom_projected_revenue {
    label: "Sum EOM Projected Revenue"
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${eom_projected_revenue} ;;
    description: "Simple formula for projecting current month revenues."
  }

  measure: sum_internal_target_revenue {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${internal_target_revenue} ;;
    description: "Revenue target in USD set by Business Controls."
  }
  #}


}
