view: fact_internal_department_costs {
  sql_table_name: 
   -- if dev -- dev_people_analytics.dbt_shared.fact_internal_department_costs
   -- if prod -- people_analytics.dbt_shared.fact_internal_department_costs
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'MARLON_MORO' ;;
## Created date:03/14/25;;
## Updated date:03/14/25;;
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
    description: "Surrogate key consisting of the month, department tiers 2 and 3."
  }

  dimension: base_month {
    type: date
    sql: ${TABLE}.base_month ;;
    description: "The month being evaluated"
  }

  dimension: department_top_level {
    type: string
    sql: ${TABLE}.department_top_level ;;
    description: "The top level department in the department hierarchy. Some examples are: R&D, S&M, G&A"
  }

  dimension: department_tier_2 {
    type: string
    sql: ${TABLE}.department_tier_2 ;;
    description: "The second department in the department route hierarchy"
  }

  dimension: department_tier_3 {
    type: string
    sql: ${TABLE}.department_tier_3 ;;
    description: "The third department in the department route hierarchy"
  }

 dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
  }

 dimension: contract_country {
    type: string
    sql: ${TABLE}.contract_country ;;
  }

  measure: headcount {
    type: sum
    sql: ${TABLE}.headcount ;;
    description: "The total of workers that were active on the first day of a given month"
  }

  measure: starters {
    type: sum
    sql: ${TABLE}.starters ;;
    description: "The total of workers that were hired throughout a given month"
  }

  measure: terminated_workers {
    type: sum
    sql: ${TABLE}.terminated_workers ;;
    description: "The total of workers that were terminated throughout a given month"
  }

  measure: worker_cost_usd {
    type: sum
    sql: ${TABLE}.worker_cost_usd ;;
    description: "The total estimated worker cost, in USD, of a given month. The Worker Cost is the sum of OTE * FLC (fully loaded cost) multiplier + benefits plan cost"
  }

#}

}
