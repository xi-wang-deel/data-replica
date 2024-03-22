view: fact_ops_workbench_custom_fields {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_ops_workbench.fact_ops_workbench_custom_fields
    -- if prod -- analytics.dbt_deel_ops_workbench.fact_ops_workbench_custom_fields
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Bohdan Karasov
## Created date: 03/07/24
## Updated date: 03/07/24
## Description: This model is for storing data about the custom field configurations and custom field values created by users related to ops workbench tasks.

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [task_id,
      custom_field_name,
      dropdown_values,
      custom_field_type,
      mandatory_level,
      custom_value,
      is_editable
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: custom_field_configuration_id {
    type: string
    hidden: yes
    sql: ${TABLE}.custom_field_configuration_id ;;
    description: "Reference to the Custom Field Value entity."
  }

  dimension: surrogate_primary_key {
    type: string
    hidden: yes
    primary_key: yes
    sql: ${TABLE}.surrogate_primary_key ;;
    description: "Primary key."
  }

  dimension: task_configuration_id {
    type: string
    hidden: yes
    sql: ${TABLE}.task_configuration_id ;;
    description: "Reference to the Task Configuration entity."
  }

  dimension: task_id {
    group_label: "Field Value"
    hidden: yes
    type: string
    sql: ${TABLE}.task_id ;;
    description: "Reference to the Task entity."
  }

  dimension: custom_value_id {
    type: string
    hidden: yes
    sql: ${TABLE}.custom_value_id ;;
    description: "Custom value ID"
  }

  dimension: custom_field_name {
    group_label: "Field Configuration"
    type: string
    sql: ${TABLE}.custom_field_name ;;
    description: "Custom field name."
  }

  dimension: dropdown_values {
    group_label: "Field Configuration"
    type: string
    sql: ${TABLE}.dropdown_values ;;
    description: "Custom field dropdown values."
  }

  dimension: custom_field_type {
    group_label: "Field Configuration"
    type: string
    sql: ${TABLE}.custom_field_type ;;
    description: "Type of custom field."
  }

  dimension: mandatory_level {
    group_label: "Field Configuration"
    type: string
    sql: ${TABLE}.mandatory_level ;;
    description: "Custom field type of mandatory level."
  }

  dimension: reference {
    group_label: "Field Configuration"
    type: string
    sql: ${TABLE}.reference ;;
    description: "Reference to identify the CustomFieldConfiguration."
  }

  dimension: redirect_to_url {
    group_label: "Field Configuration"
    type: string
    sql: ${TABLE}.redirect_to_url ;;
    description: "String with the relative url structure where the field should redirect to."
  }

  dimension: custom_value {
    group_label: "Field Value"
    type: string
    sql: ${TABLE}.custom_value ;;
    description: "Value of custom field value."
  }

  dimension: replacements {
    group_label: "Field Value"
    type: string
    sql: ${TABLE}.replacements ;;
    description: "JSON object with the replacements for the redirect_to_url of the CustomFieldConfiguration."
  }

  dimension: is_editable {
    group_label: "Field Configuration"
    type: yesno
    sql: ${TABLE}.is_editable ;;
    description: "Boolean indicating if the CustomFieldValue is editable by agents."
  }

  dimension_group: custom_field_created {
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
    sql: ${TABLE}.custom_field_created_at ;;
    description: "Timestamp from when the custom field was created."
  }

  dimension_group: custom_field_updated {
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
    sql: ${TABLE}.custom_field_updated_at ;;
    description: "Timestamp from the last time the custom field was updated."
  }

  dimension_group: custom_value_created {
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
    sql: ${TABLE}.custom_value_created_at ;;
    description: "Timestamp from when the custom value was created."
  }

  dimension_group: custom_value_updated {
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
    sql: ${TABLE}.custom_value_updated_at ;;
    description: "Timestamp from the last time the custom value was updated."
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    type: count
    drill_fields: [detail*]
  }

#}
}
