include: "../base/gainsight_success_plan.view.lkml"

view: +gainsight_success_plan {

# #####################
# MEASURES
# #####################

#{

  measure: sum_target_gld_delta {
    group_label: "SP Onboarding Measures"
    type: sum
    sql: ${TABLE}.target_gld_delta ;;
    description: "Sum of the number of days between the OF Expected Go-Live Date and Target Go-Live Date for a CS Success Plan Onboarding."
  }

  measure: sum_objective_closed_won {
    group_label: "Objective Measures"
    type: sum
    sql: ${TABLE}.objective_closed_won ;;
    drill_fields: [detail*]
    description: "Sum of objectives of status Closed Won in a success plan"
  }

  measure: sum_objective_open {
    group_label: "Objective Measures"
    type: sum
    sql: ${TABLE}.objective_open ;;
    drill_fields: [detail*]
    description: "Sum of objectives currently in an ‘Open’ state in a success plan"
  }

  measure: sum_objective_closed_lost {
    group_label: "Objective Measures"
    type: sum
    sql: ${TABLE}.objective_closed_lost ;;
    drill_fields: [detail*]
    description: "Sum of objectives of status Closed Lost in a success plan"
  }

  measure: sum_task_open {
    group_label: "Task Measures"
    type: sum
    sql: ${TABLE}.task_open ;;
    drill_fields: [detail*]
    description: "Sum of Tasks currently in an ‘Open’ state in a success plan (Open tasks from all objectives in a success plan)."
  }

  measure: sum_objective_total {
    group_label: "Objective Measures"
    type: sum
    sql: ${TABLE}.objective_total ;;
    drill_fields: [detail*]
    description: "The total number of objectives in a success plan (Open Objective count + Closed Lost Objective Count + Closed Won Objective Count)."
  }

  measure: sum_task_closed {
    group_label: "Task Measures"
    type: sum
    sql: ${TABLE}.task_closed ;;
    drill_fields: [detail*]
    description: "Sum of Tasks that are closed in a success plan (Closed tasks from all objectives in a success plan)"
  }

  measure: sum_obm_expected_first_pay_cycle_quantity_gp {
    group_label: "Employee Measures"
    type: sum
    sql: ${TABLE}.obm_expected_first_pay_cycle_quantity_gp ;;
    description: "First GP pay-cycle expected based on the OBM's input."
  }

  measure: sum_obm_expected_first_pay_cycle_quantity_eor {
    group_label: "Employee Measures"
    type: sum
    sql: ${TABLE}.obm_expected_first_pay_cycle_quantity_eor ;;
    description: "First EOR pay-cycle expected based on the OBM's input."
  }

  measure: sum_obm_expected_first_pay_cycle_quantity_hris {
    group_label: "Employee Measures"
    type: sum
    sql: ${TABLE}.obm_expected_first_pay_cycle_quantity_hris ;;
    description: "First HRIS pay-cycle expected based on the OBM's input."
  }

  measure: sum_obm_expected_first_pay_cycle_quantity_ic {
    group_label: "Employee Measures"
    type: sum
    sql: ${TABLE}.obm_expected_first_pay_cycle_quantity_ic ;;
    description: "First IC pay-cycle expected based on the OBM's input."
  }

  measure: sum_obm_expected_first_pay_cycle_quantity_shield {
    group_label: "Employee Measures"
    type: sum
    sql: ${TABLE}.obm_expected_first_pay_cycle_quantity_shield ;;
    description: "First COR pay-cycle expected based on the OBM's input."
  }

  measure: sum_obm_expected_first_pay_cycle_quantity_usp {
    group_label: "Employee Measures"
    type: sum
    sql: ${TABLE}.obm_expected_first_pay_cycle_quantity_usp ;;
    description: "First USP pay-cycle expected based on the OBM's input."
  }

  measure: sum_obm_expected_first_pay_cycle_quantity_peo {
    group_label: "Employee Measures"
    type: sum
    sql: ${TABLE}.obm_expected_first_pay_cycle_quantity_peo ;;
    description: "First PEO pay-cycle expected based on the OBM's input."
  }

  measure: sum_expected_total_mass_termination_contracts {
    group_label: "SP Measures"
    type: sum
    sql: ${expected_total_mass_termination_contracts} ;;
    description: "Number of expected # of offboardings as confirmed by the OBM with the client at the commencement of mass termination."
  }

#}


# ###########################################
# GP Onboarding Derived MEAURES / PARAMETERS
# ###########################################

#{

  measure: count_onboardings_gp_cancelled {
    group_label: "SP Onboarding Measures"
    type: count
    filters: [success_plan_type: "GP", is_cancelled: "Yes"]
    description: "Count of cancelled GP success plans, where status is 'Cancelled'"
  }

  measure: count_onboardings_gp_total {
    group_label: "SP Onboarding Measures"
    type: count
    filters: [success_plan_type: "GP"]
    description: "Total count of success plans under type 'GP'"
  }

  measure: sum_obm_expected_first_pay_cycle_quantity_gp_cancelled {
    group_label: "SP Onboarding Measures"
    type: sum
    sql: ${TABLE}.obm_expected_first_pay_cycle_quantity_gp ;;
    filters: [success_plan_type: "GP", is_cancelled: "Yes"]
    description: "Sum of obm_expected_first_pay_cycle_quantity_gp where the success plan has a status of 'Cancelled'"
  }

  measure: pct_obm_expected_first_pay_cycle_quantity_gp_cancelled {
    group_label: "SP Onboarding Measures"
    type: number
    value_format_name: percent_2
    sql: ${sum_obm_expected_first_pay_cycle_quantity_gp_cancelled} / nullif(${sum_obm_expected_first_pay_cycle_quantity_gp}, 0) ;;
    description: "The percent of obm_expected_first_pay_cycle_quantity_gp that were cancelled out of the total obm_expected_first_pay_cycle_quantity_gp"
  }

  measure: pct_onboarding_gp_cancelled {
    group_label: "SP Onboarding Measures"
    type: number
    value_format_name: percent_2
    sql: ${count_onboardings_gp_cancelled} / nullif(${count_onboardings_gp_total}, 0) ;;
    description: "The percent of success plans that were cancelled out of the total count of success plans"
  }

  measure: avg_days_onboarding_closure {
    group_label: "SP Onboarding Measures"
    type: average
    sql: ${days_onboarding_closure} ;;
    description: "AVG number of days between Active Date and Closed Date for a CS Success Plan Onboarding."
  }

  parameter: gp_onboarding_kpi_param {
    group_label: "Parameters"
    label: "GP Onboarding KPI Param"
    description: ""
    type: unquoted
    allowed_value: {label: "GP Onboarding Cancellations" value: "gp_onboarding_cancelled"}
    allowed_value: {label: "GP Employee Onboardings Cancelled" value: "gp_employee_cancelled"}
  }

  measure: dynamic_gp_onboarding_kpi {
    group_label: "Dynamic Fields"
    label: "{%
    if gp_onboarding_kpi_param._is_filtered and gp_onboarding_kpi_param._parameter_value == 'gp_onboarding_cancelled' %}Count GP Onboardings Cancelled{%
    elsif gp_onboarding_kpi_param._is_filtered and gp_onboarding_kpi_param._parameter_value == 'gp_employee_cancelled' %}Sum GP Employee Onboardings Cancelled{%
    else %}Dynamic GP Onboarding KPI{%
    endif %}"
    description: ""
    label_from_parameter: gp_onboarding_kpi_param
    type: number
    sql:
      {% if gp_onboarding_kpi_param._parameter_value == 'gp_onboarding_cancelled' %}
        ${count_onboardings_gp_cancelled}
      {% elsif gp_onboarding_kpi_param._parameter_value == 'gp_employee_cancelled' %}
        ${sum_obm_expected_first_pay_cycle_quantity_gp_cancelled}
      {% else %}
        ${count_onboardings_gp_cancelled}
      {% endif %} ;;
    drill_fields: [detail*, obm_expected_first_pay_cycle_quantity_gp]
  }

  measure: dynamic_gp_onboarding_kpi_2 {
    group_label: "Dynamic Fields"
    label: "{%
    if gp_onboarding_kpi_param._is_filtered and gp_onboarding_kpi_param._parameter_value == 'gp_onboarding_cancelled' %}Pct of Total GP Onboardings{%
    elsif gp_onboarding_kpi_param._is_filtered and gp_onboarding_kpi_param._parameter_value == 'gp_employee_cancelled' %}Pct of Total GP Employees Onboarded{%
    else %}Dynamic GP Onboarding KPI 2{%
    endif %}"
    description: ""
    value_format_name: percent_2
    label_from_parameter: gp_onboarding_kpi_param
    type: number
    sql:
      {% if gp_onboarding_kpi_param._parameter_value == 'gp_onboarding_cancelled' %}
        ${pct_onboarding_gp_cancelled}
      {% elsif gp_onboarding_kpi_param._parameter_value == 'gp_employee_cancelled' %}
        ${pct_obm_expected_first_pay_cycle_quantity_gp_cancelled}
      {% else %}
        ${pct_onboarding_gp_cancelled}
      {% endif %} ;;
  }

  parameter: dimension_grouping_param {
    group_label: "Parameters"
    label: "Dimension Grouping Param"
    description: ""
    type: unquoted
    allowed_value: {label: "Aggregate" value: "none"}
    allowed_value: {label: "Entity Name" value: "entity"}
    allowed_value: {label: "Country Name" value: "country"}
  }


  dimension: dynamic_dimension_grouping {
    group_label: "Dynamic Fields"
    label: "{%
    if dimension_grouping_param._is_filtered and dimension_grouping_param._parameter_value == 'entity' %}Entity Name{%
    elsif dimension_grouping_param._is_filtered and dimension_grouping_param._parameter_value == 'country' %}Country Name{%
    elsif dimension_grouping_param._is_filtered and dimension_grouping_param._parameter_value == 'none' %}Aggregate{%
    else %}Dynamic Dimension Grouping{%
    endif %}"
    description: ""
    label_from_parameter: dimension_grouping_param
    sql:
      {% if dimension_grouping_param._parameter_value == 'entity' %}
        ${entity_name}
      {% elsif dimension_grouping_param._parameter_value == 'country' %}
        ${success_plan_country}
      {% elsif dimension_grouping_param._parameter_value == 'none' %}
        'Aggregate'
      {% else %}
        'Aggregate'
      {% endif %} ;;
  }

  parameter: date_grouping_param {
    group_label: "Parameters"
    label: "Date Grouping Param"
    description: ""
    type: unquoted
    allowed_value: {label: "Day" value: "day"}
    allowed_value: {label: "Week" value: "week"}
    allowed_value: {label: "Month" value: "month"}
    allowed_value: {label: "Quarter" value: "quarter"}
    allowed_value: {label: "Year" value: "year"}
  }

  dimension: dynamic_current_expected_go_live_date{
    group_label: "Dynamic Fields"
    label: "{%
    if date_grouping_param._is_filtered and date_grouping_param._parameter_value == 'day' %}Current Expected Go Live Date{%
    elsif date_grouping_param._is_filtered and date_grouping_param._parameter_value == 'week' %}Current Expected Go Live Week{%
    elsif date_grouping_param._is_filtered and date_grouping_param._parameter_value == 'month' %}Current Expected Go Live Month{%
    elsif date_grouping_param._is_filtered and date_grouping_param._parameter_value == 'quarter' %}Current Expected Go Live Quarter{%
    elsif date_grouping_param._is_filtered and date_grouping_param._parameter_value == 'year' %}Current Expected Go Live Year{%
    else %}Dynamic Current Expected Go Live Date{%
    endif %}"
    description: ""
    label_from_parameter: date_grouping_param
    sql:
      {% if date_grouping_param._parameter_value == 'day' %}
        ${current_expected_go_live_date}
      {% elsif date_grouping_param._parameter_value == 'week' %}
        ${current_expected_go_live_week}
      {% elsif date_grouping_param._parameter_value == 'month' %}
        ${current_expected_go_live_month}
      {% elsif date_grouping_param._parameter_value == 'quarter' %}
        ${current_expected_go_live_quarter}
      {% elsif date_grouping_param._parameter_value == 'year' %}
        ${current_expected_go_live_year}
      {% else %}
        ${current_expected_go_live_month}
      {% endif %} ;;
  }

}
