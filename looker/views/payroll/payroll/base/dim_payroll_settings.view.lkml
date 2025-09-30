access_grant: can_access_pii_data {
  user_attribute: can_access_pii_data
  allowed_values: [ "yes" ]
}

view: dim_payroll_settings {
  label: "dim_payroll_settings"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.dim_payroll_settings
   -- if prod -- analytics.payroll.dim_payroll_settings
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 07/31/24;;
## Updated date: 07/31/24;;
## Description: 'Analytics table to storage payroll settings (pay group) per entity.The table stores active and non active payroll settings for EOR, GP and PEO payroll types';;

#}

##################
#---SETS---#
##################

#{

  set: details {
    fields: [
      organization_id,
      dim_organization.company_name,
      dim_organization.company_segment,
      payroll_legal_entity_id,
      has_entity_multiple_active_settings,
      legal_entity_name,
      experience_type,
      country_code,
      payroll_settings_name,
      created_at_date
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payroll_settings_id {
    primary_key: yes
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_settings_id ;;
    description: "Identifies the configurations that a payroll can have. It is the same as pay group configuration"
  }

  dimension: icp_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.icp_id ;;
    description: "FK for ICP database"
  }

  dimension: payroll_legal_entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "FK for entity database"
  }

  dimension: organization_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.organization_id ;;
    description: "organization id"
  }

  dimension: deactivated_by_user_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.deactivated_by_user_id ;;
    description: "ID of the user that deactivated the payroll settings"
  }

  dimension: payroll_settings_name {
    type: string
    group_label: "Payroll Setting Data"
    sql: ${TABLE}.payroll_settings_name ;;
    description: "Name of the payroll settings. It is the same as the name of payroll group"
  }

  dimension: experience_type {
    type: string
    group_label: "Payroll Setting Data"
    sql: ${TABLE}.experience_type ;;
    description: "Identifies the type of experience (GP, EOR and PEO) these settings refer to"
  }

  dimension: cycle_type {
    type: string
    group_label: "Payroll Setting Data"
    sql: ${TABLE}.cycle_type ;;
    description: "The frequency with which payroll occurs. It could be WEEKLY, BIWEEKLY, MONTHLY, BIMONTHLY, etc"
  }

  dimension: legal_entity_name {
    type: string
    group_label: "Payroll Setting Data"
    sql: ${TABLE}.legal_entity_name ;;
    description: "name of legal entity"
  }

  dimension: country_code {
    type: string
    group_label: "Payroll Setting Data"
    sql: ${TABLE}.country_code ;;
    description: "country code"
  }

  dimension: deactivation_reason {
    type: string
    group_label: "Payroll Setting Data"
    sql: ${TABLE}.deactivation_reason ;;
    description: "Payroll settings deactivation reason"
  }

  dimension: deactivation_subreason {
    type: string
    group_label: "Payroll Setting Data"
    sql: ${TABLE}.deactivation_subreason ;;
    description: "Payroll settings deactivation subreason"
  }

  dimension: deactivation_reason_additional_details {
    type: string
    group_label: "Payroll Setting Data"
    sql: ${TABLE}.deactivation_reason_additional_details ;;
    description: "Payroll settings deactivation additional details"
  }

  dimension: pay_day {
    type: string
    group_label: "Payroll Setting Data"
    sql: ${TABLE}.pay_day ;;
    description: "The payment days for cycles. Cycles with frequency higher than monthly has two or more payment days"
  }

  dimension: has_embedded_payroll_enabled {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_embedded_payroll_enabled ;;
    description: "Boolean flag to identify if the payroll setting has embedded payroll enabled.
Embedded payroll is an internal term for US Payroll.
More information: https://wiki.deel.network/en/internal/pkb/Embedded-payroll/us-embedded-payroll"
  }

  dimension: is_payroll_entity_setting_active {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_payroll_entity_setting_active ;;
    description: "Indicates is payroll settings active or not"
  }

  dimension: is_soft_gp_enabled {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_soft_gp_enabled ;;
    description: "Indicates that an entity payroll is processed by a third party"
  }

  dimension: has_entity_multiple_active_settings {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_entity_multiple_active_settings ;;
    description: "YES for entities with two or more active payroll settings (paygroups)"
  }

  dimension: is_submission_documents_enabled {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_submission_documents_enabled ;;
    description: "YES if the submission documents tab is enabled"
  }

  dimension_group: submission_documents_feature_created_at {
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
    sql: ${TABLE}.submission_documents_feature_created_at ;;
    description: "Timestamp to identify when the payroll submission documents feature has been created"
  }

  dimension_group: submission_documents_feature_updated_at {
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
    sql: ${TABLE}.submission_documents_feature_updated_at ;;
    description: "Timestamp to identify when the payroll submission documents feature has been updated"
  }

  dimension_group: created_at {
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
    description: "Timestamp to identify when the payroll settings was created"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp to identify when the payroll settings was last updated"
  }

  dimension_group: deactivated_at {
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
    sql: ${TABLE}.deactivated_at ;;
    description: "Timestamp to identify when the payroll settings was deactivated"
  }

#}

##################
#--- MEASURES ---#
##################

#{
  measure: count {
    type: count
    label: "Count Payroll Settings"
    description: "Number of payroll settings (pay groups)"
    drill_fields: [details*]
  }

#}

}
