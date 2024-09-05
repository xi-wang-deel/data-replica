view: fact_third_party_liabilities_calendar {
  label: "payroll"
  sql_table_name:
   -- if dev -- dev_analytics.dbt_payroll.fact_third_party_liabilities_calendar
   -- if prod -- analytics.dbt_payroll.fact_third_party_liabilities_calendar
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:09/04/2024;;
## Updated date:09/04/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Primary key"
  }

  dimension: liabilities_calendar_id {
    type: string
    sql: ${TABLE}.liabilities_calendar_id ;;
    description: "Liabilities calendar ID"
  }

  dimension: third_party_id {
    type: string
    sql: ${TABLE}.third_party_id ;;
    description: "Third party id"
  }

  dimension: libailities_calendar_name {
    type: string
    sql: ${TABLE}.libailities_calendar_name ;;
    description: "Calendar name"
  }

  dimension: is_calendar_active {
    type: yesno
    sql: ${TABLE}.is_calendar_active ;;
    description: "Boolean indicates if the calendar is active"
  }

  dimension_group: calendar_created {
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
    sql: ${TABLE}.calendar_created_at ;;
    description: "Calendar's created at timestamp"
  }

  dimension_group: calendar_updated {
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
    sql: ${TABLE}.calendar_updated_at ;;
    description: "Calendar updated at timestamp"
  }

  dimension: liabilities_calendar_item_id {
    type: string
    sql: ${TABLE}.liabilities_calendar_item_id ;;
    description: "Liabilities calendar item ID"
  }

  dimension_group: calendar_item_due {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.calendar_item_due_date ;;
    description: "Calendar item's created at due date"
  }

  dimension_group: accrual_period_start {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.accrual_period_start_date ;;
    description: "Accrual period start date"
  }

  dimension_group: accrual_period_end {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.accrual_period_end_date ;;
    description: "Accrual period end date"
  }

  dimension_group: calendar_item_created {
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
    sql: ${TABLE}.calendar_item_created_at ;;
    description: "Calendar item's created at timestamp"
  }

  dimension_group: calendar_item_updated {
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
    sql: ${TABLE}.calendar_item_updated_at ;;
    description: "Calendar item's updated at timestamp"
  }

  measure: count_third_party_with_calendar {
    type: count_distinct
    sql: ${third_party_id} ;;
    description: "Distinct count of liabilities third parties with calendar"
    drill_fields: [third_party_id, libailities_calendar_name, calendar_created_date]
  }

  measure: count_third_party_calendars {
    type: count_distinct
    sql: ${liabilities_calendar_id} ;;
    description: "Distinct count of liabilities calendars"
    drill_fields: [third_party_id,liabilities_calendar_id ,libailities_calendar_name, calendar_created_date]
  }



#}

}
