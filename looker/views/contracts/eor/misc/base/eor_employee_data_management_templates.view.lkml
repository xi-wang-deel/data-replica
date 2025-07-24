view: dim_employee_data_management_templates {
  sql_table_name:
   -- if dev -- dev_analytics.eor.dim_employee_data_management_templates
   -- if prod -- analytics.eor.dim_employee_data_management_templates
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'COSTANZA_FERRARIS' ;;
## Created date:07/23/25;;
## Updated date:07/23/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Unique key indicating the template and its respective data point"
  }

  dimension: template_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.template_id ;;
    description: "The template id used to reference in relationship"
  }

  dimension: template_data_point_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.template_data_point_id ;;
    description: "The unique identifier for a template data point"
  }

  dimension: data_point_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.data_point_id ;;
    description: "The data point id used to reference in relationship"
  }

  dimension: template_name {
    type: string
    group_label: "Templates"
    sql: ${TABLE}.template_name ;;
    description: "Template name"
  }

  dimension: template_alias {
    type: string
    group_label: "Templates"
    sql: ${TABLE}.template_alias ;;
    description: "Template alias"
  }

  dimension: display_order {
    type: number
    group_label: "Data Points"
    sql: ${TABLE}.display_order ;;
    description: "Order of the data point in the additional info form"
  }

  dimension: dependency_condition_match_mode {
    type: string
    group_label: "Data Points"
    sql: ${TABLE}.dependency_condition_match_mode ;;
    description: "Represents the match mode for dependency conditions"
  }

  dimension: data_point_label {
    type: string
    group_label: "Data Points"
    sql: ${TABLE}.data_point_label ;;
    description: "How data point is labeled"
  }

  dimension: data_point_alias {
    type: string
    group_label: "Data Points"
    sql: ${TABLE}.data_point_alias ;;
    description: "Alias string indicating data point"
  }

  dimension: description {
    type: string
    group_label: "Data Points"
    sql: ${TABLE}.description ;;
    description: "Description of data point"
  }

  dimension: default {
    type: string
    group_label: "Data Points"
    sql: ${TABLE}.default ;;
    description: "Default value"
  }

  dimension: validation_rule {
    type: string
    group_label: "Data Points"
    sql: ${TABLE}.validation_rule ;;
    description: "Expression containing validation rule for data point"
  }

  dimension: validation_error_message {
    type: string
    group_label: "Data Points"
    sql: ${TABLE}.validation_error_message ;;
    description: "Error message if validation rule is not satisfied"
  }

  dimension: input_type {
    type: string
    group_label: "Data Points"
    sql: ${TABLE}.input_type ;;
    description: "Type of input"
  }

  dimension: footnote {
    type: string
    group_label: "Data Points"
    sql: ${TABLE}.footnote ;;
    description: "Data point footnote"
  }

  dimension: how_to_obtain_value_link {
    type: string
    group_label: "Data Points"
    sql: ${TABLE}.how_to_obtain_value_link ;;
    description: "Link to some documentation about how to obtain the data point value"
  }

  dimension: how_to_obtain_value_link_source_name {
    type: string
    group_label: "Data Points"
    sql: ${TABLE}.how_to_obtain_value_link_source_name ;;
    description: "Source name of the how obtain data point value link"
  }

  dimension: how_to_obtain_value_text {
    type: string
    group_label: "Data Points"
    sql: ${TABLE}.how_to_obtain_value_text ;;
    description: "Description about how to obtain the value for the data point"
  }

  dimension: local_name {
    type: string
    group_label: "Data Points"
    sql: ${TABLE}.local_name ;;
    description: "Data point name in its local language"
  }

  dimension: placeholder {
    type: string
    group_label: "Data Points"
    sql: ${TABLE}.placeholder ;;
    description: "Data point placeholder"
  }

  dimension: validation_type {
    type: string
    group_label: "Data Points"
    sql: ${TABLE}.validation_type ;;
    description: "The data point validation type"
  }

  dimension: template_country {
    type: string
    group_label: "Templates"
    sql: ${TABLE}.template_country ;;
    description: ""
  }

  dimension: template_type {
    type: string
    group_label: "Templates"
    sql: ${TABLE}.template_type ;;
    description: ""
  }

  dimension: data_point_type {
    type: string
    group_label: "Data Points"
    sql: ${TABLE}.data_point_type ;;
    description: ""
  }

  dimension: data_point_name {
    type: string
    group_label: "Data Points"
    sql: ${TABLE}.data_point_name ;;
    description: ""
  }

  dimension: can_always_update_data_point_config {
    type: yesno
    group_label: "Templates"
    sql: ${TABLE}.can_always_update_data_point_config ;;
    description: "Flag indicating if the template data point config can be updated or not"
  }

  dimension: is_template_data_point_optional {
    type: yesno
    group_label: "Data Points"
    sql: ${TABLE}.is_template_data_point_optional ;;
    description: "Flag that indicates if the referenced data point is optional in the referenced template"
  }

  dimension: persist_value {
    type: yesno
    group_label: "Data Points"
    sql: ${TABLE}.persist_value ;;
    description: "Flag indicating if values for the data point in instances of that template must be stored in database"
  }

  dimension: is_sensitive {
    type: yesno
    group_label: "Data Points"
    sql: ${TABLE}.is_sensitive ;;
    description: "Boolean indicating if data point is sensitive"
  }

  dimension_group: template_created {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.template_created_at ;;
    description: "Timestamp when template was created"
  }

  dimension_group: template_data_point_created {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.template_data_point_created_at ;;
    description: "The template data point creation date"
  }

  dimension_group: template_data_point_updated {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.template_data_point_updated_at ;;
    description: "The template data point latest update date"
  }

  dimension_group: data_point_created {
    type: time
    group_label: "Timestamps"
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.data_point_created_at ;;
    description: "When data point was created"
  }

  dimension: meta {
    type: string
    group_label: "Templates"
    sql: ${TABLE}.meta ;;
    description: "Non structured data that can be used to store any kind of information about the template dynamically"
  }

  dimension: option_list_values {
    type: string
    group_label: "Data Points"
    sql: ${TABLE}.option_list_values ;;
    description: "The list of possible values for a data point validation of type OPTION_LIST"
  }

#}

}
