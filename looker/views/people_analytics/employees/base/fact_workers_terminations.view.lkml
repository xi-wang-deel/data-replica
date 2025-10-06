view: fact_workers_terminations {
  sql_table_name:
   -- if dev -- dev_people_analytics.dbt_employees.fact_workers_terminations
   -- if prod -- people_analytics.dbt_employees.fact_workers_terminations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARLON_MORO' ;;
## Created date:09/02/25;;
## Updated date:09/02/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    hidden: yes
    description: ""
  }

  dimension: worker_id {
    type: number
    sql: ${TABLE}.worker_id ;;
    description: "Worker ID of the Worker"
  }

  dimension: team_member_full_name {
    type: string
    sql: ${TABLE}.team_member_full_name ;;
    description: "The full name of the team member associated with the termination ticket."
  }

  dimension: work_email {
    type: string
    sql: ${TABLE}.work_email ;;
    description: "The worker's work email address."
  }

  dimension_group: termination {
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
    sql: ${TABLE}.termination_date ;;
    description: "The effective date of the team member's termination."
  }

  dimension: termination_type {
    type: string
    sql: ${TABLE}.termination_type ;;
    description: "Indicates whether the termination is Voluntary or Involuntary"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "Type of the contract, whether a contractor or full time employee (fte)"
  }

  measure: count_distinct_workers {
    type: count_distinct
    sql: ${team_member_full_name} ;;
    description: "The count of distinct workers (Partitioned by the name)"
  }

#}

}
