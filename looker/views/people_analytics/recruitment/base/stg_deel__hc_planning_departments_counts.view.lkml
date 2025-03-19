view: stg_deel__hc_planning_departments_counts {
  sql_table_name: 
   -- if dev -- dev_people_analytics.dbt_recruiting.stg_deel__hc_planning_departments_counts
   -- if prod -- people_analytics.dbt_recruiting.stg_deel__hc_planning_departments_counts
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'MARLON_MORO' ;;
## Created date:02/21/25;;
## Updated date:02/21/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "A surrogate key of the month and the department"
  }

  dimension: department {
    type: string
    sql: ${TABLE}.department ;;
    description: "The name of the department that the planning refers to"
  }

  dimension: planning_month {
    type: date
    sql: ${TABLE}.planning_month ;;
    description: "The month that the hc planning group and the planned role count are related to"
  }

  measure: planned_role_count {
    type: sum_distinct
    sql_distinct_key: ${unique_key};;
    sql: ${TABLE}.planned_role_count ;;
    description: "The role count for the given month and hc planning group"
  }

#}

}
