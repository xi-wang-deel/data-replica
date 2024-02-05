view: gainsight_success_plan {
  sql_table_name: dbt_success.gainsight_success_plan ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'TREVOR_PAHIGIAN' ;;
## Created date:11/08/23;;
## Updated date:11/08/23;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      success_plan_id,
      success_plan_name,
      success_plan_status,
      success_plan_type,
      due_date,
      is_overdue,
      created_date
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: success_plan_id {
    group_label: "Success Plan Dimensions"
    primary_key: yes
    type: string
    sql: ${TABLE}.success_plan_id ;;
    description: "GS unique ID for the success plan object"
  }

  dimension: creator_id {
    hidden: yes
    type: string
    sql: ${TABLE}.creator_id ;;
    description: "GS User ID for the user that created the success plan"
  }

  dimension: owner_id {
    hidden: yes
    type: string
    sql: ${TABLE}.owner_id ;;
    description: "GS User ID for the user that owns the success plan"
  }

  dimension: success_plan_type_id {
    hidden: yes
    type: string
    sql: ${TABLE}.success_plan_type_id ;;
    description: "GS type ID for the success plan"
  }

  dimension: company_id {
    hidden: yes
    type: string
    sql: ${TABLE}.company_id ;;
    description: "GS company ID associated with the success plan"
  }

  dimension: status_id {
    hidden: yes
    type: string
    sql: ${TABLE}.status_id ;;
    description: "GS status ID associated with the success plan"
  }

  dimension: entity_id {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.entity_id ;;
    description: "Entity number - this is sourced from the gainsight field: vitaly_entity_id_gc"
  }

  dimension: success_plan_name {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_name ;;
    description: "Name of the success plan in Gainsight"
  }

  dimension: success_plan_country {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_country ;;
    description: "Country of onboarding project for the success plan"
  }

  dimension: success_plan_type {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_type ;;
    description: "Value selected for the Success Plan type          "
  }

  dimension: success_plan_status {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_status ;;
    description: "Value selected for the Success Plan status"
  }

  dimension: current_status {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.current_status ;;
    description: "Current status of Success Plan i.e. the next non-complete CTA which is due for that success plan"
  }

  dimension: entity_name {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.entity_name ;;
    description: "Entity name"
  }

  dimension: success_plan_url {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_url ;;
    description: "Link to Success Plan"
    link: {
      label: "Link to Success Plan"
      url: "{{ value }}"
    }
  }

  dimension: prmpim_email {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.prmpim_email ;;
    description: "Email for the Payroll Manager or Payroll Implementation Manager"
  }

  dimension: prm_1_email {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.prm_1_email ;;
    description: "Email for the first Payroll Manager who was involved in the GP/USP project"
  }

  dimension: prm_2_email {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.prm_2_email ;;
    description: "Email for the second Payroll Manager who was involved in the GP/USP project"
  }

  dimension: pim_1_email {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.pim_1_email ;;
    description: "Email for the first Payroll Implementation Manager who was involved in the GP/USP project"
  }

  dimension: pim_2_email {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.pim_2_email ;;
    description: "Email for the second Payroll Implementation Manager who was involved in the GP/USP project"
  }

  dimension: closed_won_objective_count {
    group_label: "Success Plan Count Dimensions"
    type: number
    sql: ${TABLE}.closed_won_objective_count ;;
    description: "The number of objectives of status Closed Won in a success plan"
  }

  dimension: open_objective_count {
    group_label: "Success Plan Count Dimensions"
    type: number
    sql: ${TABLE}.open_objective_count ;;
    description: "The number of objectives currently in an ‘Open’ state in a success plan"
  }

  dimension: closed_lost_objective_count {
    group_label: "Success Plan Count Dimensions"
    type: number
    sql: ${TABLE}.closed_lost_objective_count ;;
    description: "The number of objectives of status Closed Lost in a success plan"
  }

  dimension: open_task_count {
    group_label: "Success Plan Count Dimensions"
    type: number
    sql: ${TABLE}.open_task_count ;;
    description: "The number of Tasks currently in an ‘Open’ state in a success plan (Open tasks from all objectives in a success plan)."
  }

  dimension: total_objective_count {
    group_label: "Success Plan Count Dimensions"
    type: number
    sql: ${TABLE}.total_objective_count ;;
    description: "The total number of objectives in a success plan (Open Objective count + Closed Lost Objective Count + Closed Won Objective Count)."
  }

  dimension: closed_task_count {
    group_label: "Success Plan Count Dimensions"
    type: number
    sql: ${TABLE}.closed_task_count ;;
    description: "The number of Tasks that are closed in a success plan (Closed tasks from all objectives in a success plan)"
  }

  dimension: employees_onboarded_gp {
    group_label: "Success Plan Count Dimensions"
    type: number
    sql: ${TABLE}.employees_onboarded_gp ;;
    description: "Number of GP employees onboarded"
  }

  dimension: employees_onboarded_eor {
    group_label: "Success Plan Count Dimensions"
    type: number
    sql: ${TABLE}.employees_onboarded_eor ;;
    description: "Number of EOR employees onboarded"
  }

  dimension: employees_onboarded_hris {
    group_label: "Success Plan Count Dimensions"
    type: number
    sql: ${TABLE}.employees_onboarded_hris ;;
    description: "Number of HRIS direct workers onboarded"
  }

  dimension: employees_onboarded_ics {
    group_label: "Success Plan Count Dimensions"
    type: number
    sql: ${TABLE}.employees_onboarded_ics ;;
    description: "Number of ICs onboarded"
  }

  dimension: employees_onboarded_shield {
    group_label: "Success Plan Count Dimensions"
    type: number
    sql: ${TABLE}.employees_onboarded_shield ;;
    description: "Number of Shields onboarded"
  }

  dimension: employees_onboarded_usp {
    group_label: "Success Plan Count Dimensions"
    type: number
    sql: ${TABLE}.employees_onboarded_usp ;;
    description: "Number of USPs onboarded"
  }

  dimension: employees_onboarded_peo {
    group_label: "Success Plan Count Dimensions"
    type: number
    sql: ${TABLE}.employees_onboarded_peo ;;
    description: "Number of PEOs onboarded"
  }

  dimension: percent_complete {
    group_label: "Success Plan Count Dimensions"
    type: number
    sql: ${TABLE}.percent_complete ;;
    description: "Percentage of project completion"
  }

  dimension: is_overdue {
    group_label: "Success Plan Booleans"
    type: yesno
    sql: ${TABLE}.is_overdue ;;
    description: "Flag that indicates whether a success plan is past the due date (True/False)."
  }

  dimension: start_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.start_date ;;
    description: "The date that the success plan actually started"
  }

  dimension: closed_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.closed_date ;;
    description: "The date that the success plan closed date"
  }

  dimension: due_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.due_date ;;
    description: "The due date of a success plan"
  }

  dimension: actual_go_live_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.actual_go_live_date ;;
    description: "Actual go live date of success plan"
  }

  dimension: planned_go_live_date {
    group_label: "Success Plan Dates"
    type: date
    sql: ${TABLE}.planned_go_live_date ;;
    description: "Planned go live date of success plan"
  }

  dimension_group: created {
    group_label: "Success Plan Dates"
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
    sql: ${TABLE}.created_at ;;
    description: "Timestamp of creation for the success plan"
  }

  dimension: updated_at {
    group_label: "Success Plan Dates"
    type: date_time
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp that the success plan records was last updated"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_sucess_plan {
    hidden: no
    type: count
    drill_fields: [detail*]
  }


#}

}
