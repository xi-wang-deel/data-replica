view: deel_hr_custom_field_usage {
  sql_table_name:
    -- if dev -- dev_analytics.deel_hr.deel_hr_custom_field_usage
    -- if prod -- analytics.deel_hr.deel_hr_custom_field_usage
    ;;

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}."COUNTRY_CODE" ;;
  }

  dimension_group: created {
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
    sql: ${TABLE}."CUSTOM_FIELD_CREATED_AT";;
  }

  dimension: custom_field_id {
    type: number
    sql: ${TABLE}."CUSTOM_FIELD_ID" ;;
  }

  dimension: deel_hr_custom_usage_id {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}."DEEL_HR_CUSTOM_USAGE_ID" ;;
  }

  dimension: field_name {
    type: string
    description: "Name of the custom field"
    sql: ${TABLE}."FIELD_NAME" ;;
  }

  dimension: field_type {
    type: string
    description: "Type of custom field"
    sql: ${TABLE}."FIELD_TYPE" ;;
  }

  dimension: field_value {
    type: string
    description: "Value in field"
    sql: ${TABLE}."FIELD_VALUE" ;;
  }

  dimension: field_placement {
    type: string
    description: "To define the place where we will connect the value: contract or hris_profile"
    sql: ${TABLE}."FIELD_PLACEMENT" ;;
  }

  dimension: hris_profile_id {
    type: number
    sql: ${TABLE}."HRIS_PROFILE_ID" ;;
  }

  dimension: is_country_specific_field {
    type: yesno
    sql: ${TABLE}."IS_COUNTRY_SPECIFIC_FIELD" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: team_id {
    type: number
    sql: ${TABLE}."TEAM_ID" ;;
  }

  dimension: view_location {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension_group: updated {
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
    sql: ${TABLE}."CUSTOM_FIELD_UPDATED_AT";;
  }

  dimension_group: deleted {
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
    sql: ${TABLE}."CUSTOM_FIELD_DELETED_AT";;
  }

  dimension: worker_type {
    type: string
    sql: ${TABLE}."WORKER_TYPE" ;;
  }

  dimension: default_value {
    type: string
    description: "Default value for the custom field"
    sql: ${TABLE}."DEFAULT_VALUE" ;;
  }

  dimension: provided_by_client_or_worker {
    type: string
    description: "Specifies if the custom field is to be provided by client or worker"
    sql: ${TABLE}."PROVIDED_BY_CLIENT_OR_WORKER" ;;
  }

  dimension: group_permission_set {
    type: string
    description: "Permissions set group that can view/edit this custom field"
    sql: ${TABLE}."GROUP_PERMISSION_SET" ;;
  }

  dimension: data_change_approval_policy_id {
    type: string
    description: "FK to approval_policies. Reference to the approval policy governing changes to values in this custom field"
    sql: ${TABLE}."DATA_CHANGE_APPROVAL_POLICY_ID" ;;
  }

  dimension: is_required {
    type: yesno
    description: "Specifies if the custom field is mandatory or not"
    sql: ${TABLE}."IS_REQUIRED" ;;
  }

  dimension: is_enabled {
    type: yesno
    description: "Specifies if the custom field is enabled or not"
    sql: ${TABLE}."IS_ENABLED" ;;
  }

  dimension: is_sensitive {
    type: yesno
    description: "Specifies if the custom field contains sensitive information"
    sql: ${TABLE}."IS_SENSITIVE" ;;
  }

  measure: count_custom_field_fillings {
    type: count
    drill_fields: [field_name]
  }

}
