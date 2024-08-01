include: "/looker/views/dbt_payroll/payroll/base/dim_payroll_settings.view.lkml"

view: +dim_payroll_settings {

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

  measure: count_inactive_settings {
    label: "Count Inactive Payroll Settings"
    description: "Number of inactive payroll settings"
    type: count
    filters: [is_payroll_entity_setting_active: "no"]
    drill_fields: [details*]
  }

  measure: count_active_settings {
    label: "Count Active Payroll Settings"
    description: "Number of active payroll settings"
    type: count
    filters: [is_payroll_entity_setting_active: "yes"]
    drill_fields: [details*]
  }

  measure: count_entities {
    group_label: "Entity metrics"
    label: "# Entities"
    description: "Number of entities with active or inactive payroll settings"
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
    drill_fields: [details*]
  }

  measure: count_entities_active_settings {
    group_label: "Entity metrics"
    label: "# Entities Active Settings"
    description: "Number of entities with active payroll settings"
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
    filters: [is_payroll_entity_setting_active: "yes"]
    drill_fields: [details*]
  }

  measure: count_entities_inactive_settings {
    group_label: "Entity metrics"
    label: "# Entities Inactive Settings"
    description: "Number of entities with inactive payroll settings"
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
    filters: [is_payroll_entity_setting_active: "no"]
    drill_fields: [details*]
  }


  measure: count_entities_multiple_settings {
    group_label: "Entity metrics"
    label: "# Entities 2+ Active Payroll Settings"
    description: "Number of entities with two or more active payroll settings"
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
    filters: [has_entity_multiple_active_settings: "yes"]
    drill_fields: [details*]
  }

  measure: count_organizations {
    group_label: "Organization metrics"
    label: "# Organization"
    description: "Number of organization with active or inactive payroll settings"
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [details*]
  }

  measure: count_org_active_settings {
    group_label: "Organization metrics"
    label: "# Organization Active Settings"
    description: "Number of organizations with active payroll settings"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_payroll_entity_setting_active: "yes"]
    drill_fields: [details*]
  }

  measure: count_org_inactive_settings {
    group_label: "Organization metrics"
    label: "# Organization Inactive Settings"
    description: "Number of organizations with inactive payroll settings"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_payroll_entity_setting_active: "no"]
    drill_fields: [details*]
  }


}
