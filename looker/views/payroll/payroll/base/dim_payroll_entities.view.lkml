view: dim_payroll_entities {
  label: "dim_payroll_entities"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.dim_payroll_entities
   -- if prod -- analytics.payroll.dim_payroll_entities
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 05/02/24;;
## Updated date: 05/02/24;;
## Description: View model with payroll settings data. One payroll entity could have two or more active payroll settings ;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      payroll_legal_entity_id,
      legal_entity_name,
      organization_id,
      country_code
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payroll_settings_id {
    type: string
    primary_key: yes
    group_label: "IDs"
    sql: ${TABLE}.payroll_settings_id ;;
    description: "the payroll settings for a payroll cycle. Same as pay group"
  }

  dimension: payroll_legal_entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_legal_entity_id ;;
    description: "Reference to payroll entities"
  }

  dimension: icp_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.icp_id ;;
    description: "Entity ID identification. Fk for entity model"
  }

  dimension: organization_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.organization_id ;;
    description: "FK for organization model"
  }

  dimension: cycle_type {
    type: string
    group_label: "Cycle Information"
    sql: ${TABLE}.cycle_type ;;
    description: "The frequency with which payroll occurs. It could be WEEKLY, BIWEEKLY, MONTHLY, BIMONTHLY, etc"
  }

  dimension: legal_entity_name {
    type: string
    group_label: "Entity Information"
    sql: ${TABLE}.legal_entity_name ;;
    description: "Entity name"
  }

  dimension: country_code {
    type: string
    group_label: "Entity Information"
    sql: ${TABLE}.country_code ;;
    description: "Entity country code, alpha-2 format"
  }

  dimension: payment_method {
    type: string
    group_label: "Cycle Information"
    sql: ${TABLE}.payment_method ;;
    description: "Payment method for the entity last payroll cycle. The payment method can be changed with each payroll run"
  }

  dimension: vendor {
    type: string
    group_label: "Cycle Information"
    sql: ${TABLE}.vendor ;;
    description: "Payroll software vendor with an integration with the entity. Vendor can be changed with each payroll run"
  }

  dimension: has_payroll_vendor_integration {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_payroll_vendor_integration ;;
    description: "TRUE/Yes when the entity has a payroll vendor integration"
  }

  dimension: is_payroll_vendor_integration_supported {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_payroll_vendor_integration_supported ;;
    description: "TRUE/Yes if the entity's country support vendor integration"
  }

  dimension: is_payroll_entity_setting_active {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_payroll_entity_setting_active ;;
    description: "TRUE if entity has a payroll settings active"
  }

  dimension: is_payroll_entity_active {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_payroll_entity_active ;;
    description: "TRUE if the entity has a payroll cycle created"
  }

  dimension: is_gp_expenses_enabled {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.is_gp_expenses_enabled ;;
    description: "TRUE if gp expenses is enabled for gp entities"
  }

  dimension: switched_to_deel_payment_at {
    type: date
    sql: ${TABLE}.switched_to_deel_payment_at ;;
    description: "Date of payment switch from SELF to DEEL"
  }

  dimension: payroll_region {
    type: string
    sql: ${TABLE}.payroll_region ;;
    description: "Region the country is in, as defined by the Payroll Ops team"
  }

  dimension: payroll_subregion {
    type: string
    sql: ${TABLE}.payroll_subregion ;;
    description: "Subregion the country is in, as defined by the Payroll Ops team"
  }

  dimension: payroll_region_tier {
    type: string
    sql: ${TABLE}.payroll_region_tier ;;
    description: "Tier of the region, defined by Payroll Ops team"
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
    description: "Entity creation timestamp"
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
    description: "Date on which the entity's information was last updated"
  }

  dimension_group: vendor_entity_created {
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
    sql: ${TABLE}.vendor_entity_created_at ;;
    description: "Timestamp when the entity's vendor was created"
  }

  dimension: has_contract_oid_conversion_enabled {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_contract_oid_conversion_enabled ;;
    description: "TRUE if the entity has employee id to contract oid conversion enabled"
  }

  dimension: has_entity_payroll_component_enabled {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_entity_payroll_component_enabled ;;
    description: "TRUE if the entity has payroll component enabled"
  }

  dimension_group: first_mapped_to_payroll_component {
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
    sql: ${TABLE}.first_mapped_to_payroll_component_at ;;
    description: "The timestamp of the first time the entity is mapped to a payroll component"
  }

  dimension: payroll_package_policy_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_package_policy_id ;;
    description: "Payroll package policy id"
  }

  dimension: is_multi_approvers_enabled {
    type: yesno
    group_label: "Flags"
    sql: ${payroll_package_policy_id} is not null;;
    description: "Payroll Package Multi Approvers enabled"
  }

  dimension: has_regular_cycle_closed {
    type: yesno
    group_label: "Flags"
    sql: ${TABLE}.has_regular_cycle_closed;;
    description: "YES for entities with at least one REGULAR payroll cycle with CLOSED status"
  }

  dimension: expenses_categories_last_updated_by_id {
    type: string
    group_label: "Expenses Categories Mapping"
    sql: ${TABLE}.expenses_categories_last_updated_by_id;;
    description: "Profile ID of the user who updated the categories mapping"
  }

  dimension: expenses_categories_last_updated_by_email {
    type: string
    group_label: "Expenses Categories Mapping"
    sql: ${TABLE}.expenses_categories_last_updated_by_email;;
    description: "Email of the user who updated the categories mapping"
  }

  dimension: expenses_categories_last_updated_by_name {
    type: string
    group_label: "Expenses Categories Mapping"
    sql: ${TABLE}.expenses_categories_last_updated_by_name;;
    description: "Name of the user who updated the categories mapping"
  }

  dimension: expenses_component_mapping_status {
    type: string
    group_label: "Expenses Categories Mapping"
    sql: ${TABLE}.expenses_component_mapping_status;;
    description: "Status of the categories mapping"
  }

  dimension: count_expenses_categories_mapped {
    type: number
    group_label: "Expenses Categories Mapping"
    sql: ${TABLE}.count_expenses_categories_mapped;;
    description: "Number of categories mapped"
  }

  dimension_group: expenses_categories_last_updated_at {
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
    group_label: "Expenses Categories Mapping"
    sql: ${TABLE}.expenses_categories_last_updated_at ;;
    description: "The timestamp of when categories mapping was updated for the last time"
  }

  dimension: experience_type {
    type: string
    sql: ${TABLE}.experience_type ;;
    description: "The entity's experience type"
  }




#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    label: "# payroll entities"
    description: "Count of Entities with payroll settings active"
    type: count
    drill_fields: [detail*]
  }

  measure: count_entities_contract_oid_conversion_enabled {
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
    filters: [has_contract_oid_conversion_enabled: "yes"]
    description: "Count the distinct number of entities with contract oid conversion feature enabled"
    drill_fields: [detail*]
  }

  measure: count_payroll_entities {
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
    description: "Count the distinct number of payroll entities"
    drill_fields: [detail*]
  }

#}

}
