include: "/looker/views/dbt_payroll/global_payroll/base/dim_gp_entities.view.lkml"
view: +dim_gp_entities {

  measure: count_entities {
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
  }

  # measure: count_active_entities {
  #   type: count_distinct
  #   sql: ${payroll_legal_entity_id} ;;
  #   filters: [is_payroll_entity_active: "yes"]
  #   description: "count of gp entities with at least one contract in the current payroll cycle"
  # }

  # measure: count_inactive_entities {
  #   type: count_distinct
  #   sql: ${payroll_legal_entity_id} ;;
  #   filters: [is_payroll_entity_setting_active: "no"]
  #   description: "count of gp entities with where the payroll setting for that entity is inactive"
  # }

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
  }

  # measure: count_active_organizations {
  #   type: count_distinct
  #   sql: ${organization_id} ;;
  #   filters: [is_payroll_entity_active: "yes"]
  #   description: "count of organizations with at least one gp contract in the current payroll cycle"
  # }

  # measure: pct_entities_active {
  #   type: percent_of_total
  #   sql: ${count_active_entities} / ${count_entities} ;;
  #   description: "count of organizations with at least one gp contract in the current payroll cycle"
  # }

  measure: avg_entity_onboarding_time {
    type: average
    value_format_name: decimal_1
    sql: ${time_to_onboard_entity_days} ;;
    description: "Avg number of business days to onboard the entity"
  }

  measure: count_chart_account {
    type: sum
    value_format_name: decimal_0
    sql: ${number_chart_account} ;;
    description: "Number of chart accounts"
  }


}
