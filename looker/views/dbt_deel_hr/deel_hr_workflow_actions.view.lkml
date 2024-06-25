view: deel_hr_workflow_actions {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_hr.deel_hr_hris_workflow_actions
    -- if prod -- analytics.dbt_deel_hr.deel_hr_hris_workflow_actions
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'GUILLERMO_GARCIA' ;;
## Created date:10/24/23;;
## Updated date:10/24/23;;
## Description:None;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: workflow_action_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.workflow_action_id ;;
    description: ""
  }

  dimension: action_name {
    type: string
    sql: ${TABLE}.action_name ;;
    description: ""
  }

  dimension: action_description {
    type: string
    sql: ${TABLE}.action_description ;;
    description: ""
  }

  dimension: action_display_name {
    type: string
    sql: ${TABLE}.action_display_name ;;
    description: ""
  }

  dimension: next_step_id {
    type: number
    sql: ${TABLE}.next_step_id ;;
    description: ""
  }

  dimension: workflow_action_oid {
    type: string
    sql: ${TABLE}.workflow_action_oid ;;
    description: ""
  }

  dimension: is_fully_defined {
    type: yesno
    sql: ${TABLE}.is_fully_defined ;;
    description: ""
  }

  dimension: hris_workflow_id {
    type: number
    sql: ${TABLE}.hris_workflow_id ;;
    description: ""
  }

  dimension: is_automate_payroll_approval {
    type: yesno
    sql: ${TABLE}.is_automate_payroll_approval ;;
    description: "indicates if payroll approval is automated"
  }

  dimension: is_automate_payroll_submit {
    type: yesno
    sql: ${TABLE}.is_automate_payroll_submit ;;
    description: "indicates if payroll submission is automated"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
