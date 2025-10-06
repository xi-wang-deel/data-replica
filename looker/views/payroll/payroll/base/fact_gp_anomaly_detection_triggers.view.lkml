view: fact_gp_anomaly_detection_triggers {
label: "payroll"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_gp_anomaly_detection_triggers
   -- if prod -- analytics.payroll.fact_gp_anomaly_detection_triggers
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:12/20/2024;;
## Updated date:12/20/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: hris_triggers_id {
    type: number
    sql: ${TABLE}.hris_triggers_id ;;
    description: "Primary key for the HRIS trigger table"
  }

  dimension: hris_trigger_type_id {
    type: number
    sql: ${TABLE}.hris_trigger_type_id ;;
    description: "HRIS trigger type ID"
  }

  dimension: hris_workflow_id {
    type: number
    sql: ${TABLE}.hris_workflow_id ;;
    description: "hris workflow primary key"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "associates a workflow to an organization so the data will be queries only from this org"
  }

  dimension: offset_units {
    type: string
    sql: ${TABLE}.offset_units ;;
    description: "Defines the units for the date offset (e.g., days, weeks)"
  }

  dimension: offset_direction {
    type: string
    sql: ${TABLE}.offset_direction ;;
    description: "Defines the offset direction as before or after a reference event"
  }

  dimension: trigger_description {
    type: string
    sql: ${TABLE}.trigger_description ;;
    description: "Description of the trigger."
  }

  dimension: trigger_field {
    type: string
    sql: ${TABLE}.trigger_field ;;
    description: "Field that got triggered. E.g, 'dateOfBirth'."
  }

  dimension: trigger_type {
    type: string
    sql: ${TABLE}.trigger_type ;;
    description: "Type of the trigger. E.g, 'date'."
  }

  dimension: repeat_interval {
    type: number
    sql: ${TABLE}.repeat_interval ;;
    description: "Interval between each trigger execution in seconds when the trigger type is set to repeat"
  }

  dimension: is_fully_defined {
    type: yesno
    sql: ${TABLE}.is_fully_defined ;;
    description: "Indicates whether the trigger is fully defined"
  }

  dimension_group: last_triggered {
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
    sql: ${TABLE}.last_triggered_at ;;
    description: "last time the workflow was executed"
  }

  dimension_group: next_trigger {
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
    sql: ${TABLE}.next_trigger_at ;;
    description: "next time the workflow should be triggered, it is used to determine when we need to trigger it again in case of a REPEAT trigger."
  }

  measure: count_triggers {
    type: count_distinct
    sql: ${hris_triggers_id} ;;
    value_format_name: decimal_0
    description: "Count distinct triggers"
    drill_fields: [trigger_description, trigger_field, trigger_type, last_triggered_raw, next_trigger_raw]
  }

#}

}
