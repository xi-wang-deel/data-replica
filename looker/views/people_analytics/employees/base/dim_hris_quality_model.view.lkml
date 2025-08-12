view: dim_hris_quality_model {
  sql_table_name: 
   -- if dev -- dev_people_analytics.dbt_employees.dim_hris_quality_model
   -- if prod -- people_analytics.dbt_employees.dim_hris_quality_model
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'LUCAS_MANZATTO' ;;
## Created date:08/07/25;;
## Updated date:08/07/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    primary_key: yes
    description: "The unique key of the table. Surrogate of Worker ID and error type"
  }

  dimension: worker_id {
    type: number
    sql: ${TABLE}.worker_id ;;
    description: "Worker ID of the Worker"
  }

  dimension: preferred_name {
    type: string
    sql: ${TABLE}.preferred_name ;;
    description: "The worker's full name."
  }

  dimension: department {
    type: string
    sql: ${TABLE}.department ;;
    description: ""
  }

  dimension: department_top_level {
    type: string
    sql: ${TABLE}.department_top_level ;;
    description: ""
  }

    dimension_group: worker_start_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.worker_start_date ;;
    description: "Start date of the worker. May differ from the Contract Start date if the worker has changed contracts in the past."
  }

  dimension: worker_status {
    type: string
    sql: ${TABLE}.worker_status ;;
    description: "Employment hiring status of the worker. Possible statuses include: 

draft - Quote is still a draft
quote_requires_changes - Quote requires changes regarding worker details, contract details, etc.
pending_invite - Pending an invitation to be sent to the worker
invited - Invitation to join Deel has been sent to the worker
onboarding - Worker is currently onboarding (e.g. pending signatures or document submissions)
onboarding_at_risk - Worker onboarding is at risk, i.e. close to deadlines
onboarding_overdue - Worker onboarding steps (e.g. signatures, documents) are overdue
onboarded - Worker is fully-onboarded
active - Worker is active i.e. working
offboarding - Worker is offboarding
inactive - Worker is no longer active"
  }

  dimension: acquired_org {
    type: string
    sql: ${TABLE}.acquired_org ;;
    description: "It identifies the company that Deel bought and the contract originally refers to"
  }

  dimension: error_type {
    type: string
    sql: ${TABLE}.error_type ;;
    description: ""
  }

  dimension: error_description {
    type: string
    sql: ${TABLE}.error_description ;;
    description: ""
  }

  dimension: failing_value {
    type: string
    sql: ${TABLE}.failing_value ;;
    description: ""
  }

  dimension: expected_value {
    type: string
    sql: ${TABLE}.expected_value ;;
    description: ""
  }

#}

}
