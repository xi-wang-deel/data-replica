view: peo_benefit_windows {
  sql_table_name:
   -- if dev -- dev_analytics.peo.peo_benefit_windows
   -- if prod -- analytics.peo.peo_benefit_windows
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:11/15/24;;
## Updated date:11/15/24;;
## Description:'PEO Benefit windows data.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: peo_benefit_window_id {
    type: number
    sql: ${TABLE}.peo_benefit_window_id ;;
    description: "Unique identifier of the Benefit Window"
  }

  dimension: peo_client_id {
    type: number
    sql: ${TABLE}.peo_client_id ;;
    description: "Unique identifier of the PEO Client"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Status of Benefit window as seen on Admin platform (NOT STARTED, ACTIVE, or EXPIRED)"
  }

  dimension_group: start_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter
    ]
    sql: ${TABLE}.start_date ;;
    description: "Start date of the Benefit window"
  }

  dimension_group: end_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter
    ]
    sql: ${TABLE}.end_date ;;
    description: "End date of the Benefit window"
  }

  dimension_group: onboarding_deadline {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter
    ]
    sql: ${TABLE}.onboarding_deadline ;;
    description: "PEO client's onboarding deadline date"
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter
    ]
    sql: ${TABLE}.created_at ;;
    description: "When the Benefit window was created"
  }

  dimension_group: updated_at {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp when the Benefit window was last updated"
  }

#}

}