view: sales_attainment_quotas {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_sales.sales_attainment_quotas
    -- if prod -- analytics.dbt_sales.sales_attainment_quotas
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PETTER_PREMBERG' ;;
## Created date:01/19/24;;
## Updated date:01/19/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension_group: quota {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.quota_date ;;
    description: "The date quotas are for"
  }

  dimension: user_id {
    type: string
    sql: ${TABLE}.user_id ;;
    description: "Salesforce User ID of the user the quota is for"
  }

  dimension: user_name {
    type: string
    sql: ${TABLE}.user_name ;;
    description: "Name of the user the quota is for"
  }

  dimension_group: start_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.start_date ;;
    description: "Date when the user started in Deel"
  }

  dimension: months_in_deel {
    type: number
    sql: ${TABLE}.months_in_deel ;;
    description: "Number of month the user has been in Deel"
  }

  dimension_group: termination_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.termination_date ;;
    description: "The user's last day in Deel"
  }

  dimension: fully_ramped {
    type: yesno
    sql: ${TABLE}.fully_ramped ;;
    description: "True if the user was fully ramped for the month in question"
  }

  dimension: ramp_percentage {
    type: number
    sql: ${TABLE}.ramp_percentage ;;
    description: "Percentage the user was ramped in the month in question"
    value_format_name: percent_0
  }

  dimension_group: current_role_start_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.current_role_start_date ;;
    description: "Date when the user started in their current role"
  }

  dimension: segment {
    type: string
    sql: ${TABLE}.segment ;;
    description: "Segment of the user the quota is for"
  }

  dimension: on_leave {
    type: yesno
    sql: ${TABLE}.on_leave ;;
    description: "True if the user was on leave in the month in question"
  }

  dimension: region {
    type: string
    sql: ${TABLE}.region ;;
    description: "Region of the user the quota is for"
  }

  dimension: subregion {
    type: string
    sql: ${TABLE}.subregion ;;
    description: "Sub-region of the user the quota is for"
  }

  dimension: sales_team {
    type: string
    sql: ${TABLE}.sales_team ;;
    description: "Team of the user the quota is for"
  }

  dimension: role {
    type: string
    sql: ${TABLE}.role ;;
    description: "Role of the user the quota is for"
  }

  dimension: manager {
    type: string
    sql: ${TABLE}.manager ;;
    description: "Manager of the user the quota is for"
  }

  measure: new_biz_quota {
    type: sum
    sql: ${TABLE}.new_biz_quota ;;
    value_format_name: usd
  }

  measure: expansion_quota {
    type: sum
    sql: ${TABLE}.expansion_quota ;;
    value_format_name: usd
  }

  measure: total_quota {
    type: sum
    sql: ${TABLE}.total_quota ;;
    value_format_name: usd
  }

  measure: revenue_credited_new_biz {
    type: sum
    sql: ${TABLE}.revenue_credited_new_biz ;;
    value_format_name: usd
  }

  measure: revenue_credited_expansion {
    type: sum
    sql: ${TABLE}.revenue_credited_expansion ;;
    value_format_name: usd
  }

  measure: revenue_credited_total {
    type: sum
    sql: ${TABLE}.revenue_credited_total ;;
    value_format_name: usd
  }
  }
