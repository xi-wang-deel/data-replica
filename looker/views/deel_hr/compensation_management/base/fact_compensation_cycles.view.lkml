view: fact_compensation_cycles {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_hr.fact_compensation_cycles
   -- if prod -- analytics.deel_hr.fact_compensation_cycles
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'FLORIS_EEKEN' ;;
## Created date:06/20/25;;
## Updated date:06/20/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: cycle_id {
    type: string
    sql: ${TABLE}.cycle_id ;;
    primary_key: yes
    description: "The unique identifier for the compensation cycle."
  }

  dimension: cycle_name {
    type: string
    sql: ${TABLE}.cycle_name ;;
    description: "The name of the compensation cycle."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The unique identifier for the organization associated with the compensation cycle."
  }

  dimension: allow_salary_merit {
    type: yesno
    sql: ${TABLE}.allow_salary_merit ;;
    description: "Indicates whether salary adjustments based on merit are allowed during the compensation cycle."
  }

  dimension: allow_salary_market {
    type: yesno
    sql: ${TABLE}.allow_salary_market ;;
    description: "Indicates whether salary adjustments based on market data are allowed during the compensation cycle."
  }

  dimension: allow_managers_to_edit_performance_scores {
    type: yesno
    sql: ${TABLE}.allow_managers_to_edit_performance_scores ;;
    description: "Indicates whether managers are allowed to edit performance scores during the compensation cycle."
  }

  dimension: is_published {
    type: yesno
    sql: ${TABLE}.is_published ;;
    description: "Indicates whether the compensation cycle has been published."
  }

  dimension: is_org_first_cycle {
    type: yesno
    sql: ${TABLE}.is_org_first_cycle ;;
    description: "Indicates whether this is the first compensation cycle for the organization."
  }

  dimension_group: cycle_start_date {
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
    sql: ${TABLE}.cycle_start_date ;;
    description: "The date when the compensation cycle is scheduled to start."
  }

  dimension_group: cycle_end_date {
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
    sql: ${TABLE}.cycle_end_date ;;
    description: "The date when the compensation cycle is scheduled to end."
  }

  dimension_group: cycle_ended_at {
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
    sql: ${TABLE}.cycle_ended_at ;;
    description: "The timestamp when the compensation cycle actually ended."
  }

  dimension_group: cycle_created_at {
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
    sql: ${TABLE}.cycle_created_at ;;
    description: "The timestamp when the compensation cycle was created."
  }

#}

}
