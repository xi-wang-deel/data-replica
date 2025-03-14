view: fact_internal_cogs_costs {
  sql_table_name: 
   -- if dev -- dev_people_analytics.dbt_shared.fact_internal_cogs_costs
   -- if prod -- people_analytics.dbt_shared.fact_internal_cogs_costs

   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'MARLON_MORO' ;;
## Created date:03/13/25;;
## Updated date:03/13/25;;
## Description:None;;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: unique_key {
    type: string
    hidden: yes
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate key consisting of the month, finance department and job title"
  }

  dimension: base_month {
    type: date
    sql: ${TABLE}.base_month ;;
    description: ""
    allow_fill: no
  }

  dimension: finance_department {
    type: string
    sql: ${TABLE}.finance_department ;;
    description: ""
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: ""
  }

  dimension: simplified_job_title {
    type: string
    sql: ${TABLE}.simplified_job_title ;;
    description: ""
  }

  measure: active_workers {
    type: sum
    sql: ${TABLE}.active_workers ;;
    description: ""
  }

  measure: new_workers {
    type: sum
    sql: ${TABLE}.new_workers ;;
    description: ""
  }

  measure: termed_workers {
    type: sum
    sql: ${TABLE}.termed_workers ;;
    description: ""
  }

  measure: flc_usd {
    type: sum
    sql: ${TABLE}.flc_usd ;;
    description: ""
    value_format: "0.00"
  }

#}

}
