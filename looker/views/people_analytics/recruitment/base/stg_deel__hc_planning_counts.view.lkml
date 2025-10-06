view: stg_deel__hc_planning_counts {
  sql_table_name:
   -- if dev -- dev_people_analytics.dbt_recruiting.stg_deel__hc_planning_counts
   -- if prod -- people_analytics.dbt_recruiting.stg_deel__hc_planning_counts
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARLON_MORO' ;;
## Created date:02/18/25;;
## Updated date:02/18/25;;
## Description:;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "A surrogate key of the month and the hc planning group"
  }

  dimension: hc_planning_group {
    type: string
    sql: ${TABLE}.hc_planning_group ;;
    description: "How the teams are grouped in Deel for roles division"
  }

  dimension: planning_month {
    type: date
    sql: ${TABLE}.planning_month ;;
    description: "The month that the role count is refering to"
    allow_fill: no
  }

  measure: planned_role_count {
    type: sum_distinct
    sql_distinct_key: ${unique_key};;
    sql: ${TABLE}.planned_role_count ;;
    description: "The role count for the given month and hc planning group"
  }

#}

}
