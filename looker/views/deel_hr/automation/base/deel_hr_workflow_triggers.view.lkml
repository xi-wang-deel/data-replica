view: deel_hr_workflow_triggers {
  sql_table_name:
    -- if dev -- dev_analytics.deel_hr.deel_hr_hris_triggers
    -- if prod -- analytics.deel_hr.deel_hr_hris_triggers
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

  dimension: hris_triggers_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.hris_triggers_id ;;
    description: ""
  }

  dimension: hris_trigger_type_id {
    type: number
    sql: ${TABLE}.hris_trigger_type_id ;;
    description: ""
  }

  dimension: trigger_name {
    type: string
    sql: ${TABLE}.trigger_name ;;
    description: ""
  }

  dimension: trigger_description {
    type: string
    sql: ${TABLE}.trigger_description ;;
    description: ""
  }

  dimension: firing_rule {
    type: string
    sql: ${TABLE}.firing_rule ;;
    description: ""
  }

  dimension: trigger_display_name {
    type: string
    sql: ${TABLE}.trigger_display_name ;;
    description: ""
  }

  dimension: display_name {
    type: string
    sql: ${TABLE}.display_name ;;
    description: "the name of the specific trigger that is selected and triggered"
  }

  dimension: condition_mapping {
    type: string
    sql: ${TABLE}.condition_mapping ;;
    description: "the condition chosed when selecting a specific trigger"
  }

  dimension: parameters {
    type: string
    sql: ${TABLE}.parameters ;;
    description: ""
  }

  dimension: hris_workflow_id {
    type: number
    sql: ${TABLE}.hris_workflow_id ;;
    description: ""
  }

  dimension: next_step_id {
    type: number
    sql: ${TABLE}.next_step_id ;;
    description: ""
  }

  dimension: assigned_event {
    type: string
    sql: ${TABLE}.assigned_event ;;
    description: ""
  }

  dimension: offset_direction {
    type: string
    sql: ${TABLE}.offset_direction ;;
    description: ""
  }

  dimension: repeat_interval {
    type: number
    sql: ${TABLE}.repeat_interval ;;
    description: ""
  }

  dimension: date_offset {
    type: number
    sql: ${TABLE}.date_offset ;;
    description: ""
  }

  dimension: is_fully_defined {
    type: yesno
    sql: ${TABLE}.is_fully_defined ;;
    description: ""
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

  measure: count_of_different_triggers {
    hidden: no
    type: count_distinct
    sql: ${hris_trigger_type_id};;
    }
#}

}
