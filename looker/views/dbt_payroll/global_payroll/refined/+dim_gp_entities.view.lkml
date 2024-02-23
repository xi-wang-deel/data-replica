include: "/looker/views/dbt_payroll/global_payroll/base/dim_gp_entities.view.lkml"
view: +dim_gp_entities {


  measure: count_organizations {
    group_label: "Count metrics"
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [details*]
  }

  measure: avg_entity_onboarding_time {
    group_label: "Time metrics"
    type: average
    value_format_name: decimal_1
    sql: ${time_to_onboard_entity_days} ;;
    description: "Avg number of business days to onboard the entity"
  }

  measure: average_time_since_first_payroll_cycle_days {
    group_label: "Time metrics"
    description: "Average time since first payroll cycle generated"
    type: average
    value_format_name: decimal_1
    sql: DATEDIFF(day, ${TABLE}."FIRST_PAYROLL_CYCLE_GENERATED_AT", CURRENT_DATE());;
  }

  measure: average_time_since_first_payroll_cycle_months {
    group_label: "Time metrics"
    description: "Average time since first payroll cycle generated"
    type: average
    value_format_name: decimal_1
    sql: ${time_since_first_payroll_cycle_days}/30;;
  }

  measure: count_chart_account {
    group_label: "Count metrics"
    type: sum
    value_format_name: decimal_0
    sql: ${number_chart_account} ;;
    description: "Number of chart accounts"
    drill_fields: [details*]
  }


  measure: number_customer_deliverables {
    group_label: "Count metrics"
    label: "Count Customer Deliverables"
    description: "Number of deliverables (documents) per entity"
    type: sum
    value_format_name: decimal_0
    sql: ${TABLE}."COUNT_CUSTOMER_DELIVERABLES" ;;
    drill_fields: [details*]
  }

  measure: count_entity_gp_app_feature {
    group_label: "Count feature metrics"
    label: "Count Entities Enabled GP App feature"
    description: "Number of entities that allowed GP employee app access feature"
    type: count
    filters: [has_allowed_gp_employee_app_access: "Yes"]
    drill_fields: [details*]
  }

  measure: count_entity_gp_deliverables_feature {
    group_label: "Count feature metrics"
    label: "Count Entities Enabled GP Customer Deliverables"
    description: "Number of entities that enabled GP customer deliverables feature"
    type: count
    filters: [is_gp_customer_deliverables_enabled: "Yes"]
    drill_fields: [details*]
  }

  measure: count_active_gp_contracts {
    group_label: "Contract metrics"
    label: "Count Active GP contracts"
    description: "Number of active gp contracts"
    type: sum
    value_format_name: decimal_0
    sql: ${TABLE}.count_active_gp_contracts ;;
    drill_fields: [details*]
  }


}
