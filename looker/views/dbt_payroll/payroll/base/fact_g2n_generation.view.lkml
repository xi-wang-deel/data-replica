view: fact_g2n_generation {
  label: "fact_g2n_generation"
  sql_table_name:
   -- if dev -- dev_analytics.dbt_payroll.fact_g2n_generation
   -- if prod -- analytics.dbt_payroll.fact_g2n_generation
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 05/02/24;;
## Updated date: 05/02/24;;
## Description: Explore with all attempt records for EOR Deel G2N generation, which can be successful or not;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      payroll_event_id,
      g2n_generation_status,
      is_last_g2n_generation_in_cycle,
      g2n_generation_started_at_time
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: async_task_id {
    type: string
    primary_key: yes
    group_label: "IDs"
    sql: ${TABLE}.async_task_id ;;
    description: "Table PK. Identify the task to generate a Deel G2N"
  }

  dimension: payroll_event_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_event_id ;;
    description: "Reference to payroll events"
  }

  dimension: g2n_generation_description {
    type: string
    group_label: "G2N Generation Fields"
    sql: ${TABLE}.g2n_generation_description ;;
    description: "User friendly description of an individual attempt to generate a Deel G2N"
  }

  dimension: g2n_generation_status {
    type: string
    group_label: "G2N Generation Fields"
    sql: ${TABLE}.g2n_generation_status ;;
    description: "The status of the attempt to generate the Deel G2N"
  }

  dimension: is_last_g2n_generation_in_cycle {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_last_g2n_generation_in_cycle ;;
    description: "TRUE if the attempt is the most recent for each payroll cycle"
  }

  dimension_group: g2n_generation_started_at {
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
    sql: ${TABLE}.g2n_generation_started_at ;;
    description: "The time the Deel G2N generation task finished executing, can be used to track the time it took to complete the task"
  }

  dimension_group: g2n_generation_ended_at {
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
    sql: ${TABLE}.g2n_generation_ended_at ;;
    description: "The time the Deel G2N generation task started executing, can be used to track the time it took to complete the task"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    label: "# g2n generation"
    description: "Count of all Deel G2N generation attempts. It counts the completed and failed attempts"
    type: count
    drill_fields: [detail*]
  }

#}

}
