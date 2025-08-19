include: "../base/dim_gp_entities.view.lkml"
view: +dim_gp_entities {


  dimension: is_deactivated_entity {
    group_label: "Entity Information"
    description: "Boolean flag from payroll settings table if an entity has a deactivated at timestamp"
    type: yesno
    sql:${TABLE}."GP_ENABLED_AT" is not null and not ${TABLE}."IS_PAYROLL_ENTITY_SETTING_ACTIVE" ;;
  }

  dimension: has_parallel_payroll {
    group_label: "Entity Information"
    description: "Boolean flag identify entities that run parallel payroll"
    type: yesno
    sql:${TABLE}."FIRST_PARALLEL_PAYROLL_CYCLE_GENERATED_AT" IS NOT NULL;;
  }

  dimension:  count_gp_contracts{
    hidden: yes
    type: number
    description: "Count active GP contracts"
    sql: ${TABLE}.count_active_gp_contracts  ;;
  }

  measure: median_count_gp_contracts {
    group_label: "Count metrics"
    type: number
    label: "Median # current active gp contracts"
    description: "Median number of currently active GP contracts"
    value_format: "0"
    sql: median(${count_gp_contracts} );;
  }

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

  measure: median_entity_onboarding_time {
    group_label: "Time metrics"
    type: number
    value_format_name: decimal_1
    sql: median(${time_to_onboard_entity_days}) ;;
    description: "Median number of business days to onboard the entity"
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

  measure: count_cost_centers {
    group_label: "Count feature metrics"
    label: "Count Cost Centers"
    description: "Number of all time cost centers"
    type: sum
    value_format_name: decimal_0
    sql: ${TABLE}.count_cost_centers ;;
    drill_fields: [details*]
  }

  dimension: has_cost_centers {
    group_label: "Entity Information"
    description: "Boolean flag to identify if entity has set up cost centers"
    type: yesno
    sql: ${TABLE}.count_cost_centers > 0 ;;
  }

  measure: count_entities_with_cost_centers {
    group_label: "Count feature metrics"
    label: "Count Entities with Cost Centers"
    description: "Number of entities with cost centers"
    type: count_distinct
    value_format_name: decimal_0
    sql: ${payroll_legal_entity_id} ;;
    filters: [has_cost_centers: "yes"]
    drill_fields: [
      payroll_legal_entity_id,
      legal_entity_name,
      organization_id,
      country_code,
      count_cost_centers
      ]
  }

  dimension: is_entity_churned_during_onboarding {
    group_label: "USP metrics"
    label: "Entities Churned During Onboarding"
    description: "Boolean indicates if entity has deactivated but never submitted their first regular cycle"
    type: yesno
    sql:  ${deactivated_date} is not null and ${first_regular_payroll_submitted_at_date} is null ;;
  }

  dimension: has_payroll_implementation_tracker {
    group_label: "Entity Information"
    description: "Boolean flag identify entities that has payroll implementation tracker board"
    type: yesno
    sql:${TABLE}.payroll_implementation_tracker_board_id IS NOT NULL;;
  }

  measure: count_entities_churned_during_onboarding {
    group_label: "USP metrics"
    label: "Count Entities Churned During Onboarding"
    description: "Number of entities who have deactivated but never submitted their first regular cycle"
    type: count_distinct
    value_format_name: decimal_0
    sql: ${payroll_legal_entity_id} ;;
    filters: [is_entity_churned_during_onboarding: "yes"]
    drill_fields: [
      payroll_legal_entity_id,
      legal_entity_name,
      organization_id,
      country_code,
      first_regular_payroll_cycle_generated_date,
      deactivated_date,
      first_regular_payroll_cycle_end_at_date,
      first_regular_payroll_submitted_at_date
    ]
  }

  measure: count_gp_employees_in_last_approved_regular_cycle {
    group_label: "Count metrics"
    label: "Count Gp Employees in the Last Approved Regular Cycle"
    description: "Number of gp employees in the last approved regular cycle per entity"
    type: sum
    value_format_name: decimal_0
    sql: ${gp_employees_in_last_approved_regular_cycle} ;;
  }

  measure: count_gp_entities_with_implementation_board {
    group_label: "Count metrics"
    label: "GP Entities with Implementation Board"
    description: "Number of gp employees in the last approved regular cycle per entity"
    type: count_distinct
    value_format_name: decimal_0
    sql: ${payroll_legal_entity_id} ;;
    filters: [payroll_implementation_tracker_board_id: "-NULL"]
  }

  measure: count_gp_entities_with_gl_configured {
    group_label: "Count metrics"
    label: "GP Entities with Global Ledger Configured"
    description: "Number of gp entities with global ledger configured, count chart accounts > 0"
    type: count_distinct
    value_format_name: decimal_0
    sql: ${payroll_legal_entity_id} ;;
    filters: [is_gl_configured: "yes"]
    drill_fields: [payroll_legal_entity_id, legal_entity_name, last_gl_report_created_date]
  }

  measure: count_gp_entities_gl_configured_with_cost_centers {
    group_label: "Count metrics"
    label: "GP Entities with Global Ledger Configured w Cost Centers"
    description: "Number of gp entities with global ledger configured, count chart accounts > 0 and count cost centers > 0"
    type: count_distinct
    value_format_name: decimal_0
    sql: ${payroll_legal_entity_id} ;;
    filters: [is_gl_configured_with_cost_centers: "yes"]
    drill_fields: [payroll_legal_entity_id, legal_entity_name, last_gl_report_created_date]
  }




}
