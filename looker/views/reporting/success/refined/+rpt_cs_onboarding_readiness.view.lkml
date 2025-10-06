include: "../base/rpt_cs_onboarding_readiness.view.lkml"

view: +rpt_cs_onboarding_readiness {

##################
#---PARAMETERS---#
##################

#{
  parameter: expected_go_live_date_parameter {
    type: unquoted
    allowed_value: {
      label: "OF Expected Go-Live Date"
      value: "of_gld"
    }
    allowed_value: {
      label: "Current Expected Go-Live Date"
      value: "current_gld"
    }
    allowed_value: {
      label: "Target Go-Live Date"
      value: "target_gld"
    }
    default_value: "of_gld"
    description: "Select an option for Go-Live Date (based on OF Expected Go-Live Date, Current Expected Go-Live Date or Target Go-Live Date)."
  }

  parameter: is_client_readiness_delay_parameter {
    type: unquoted
    allowed_value: {
      label: "OF Expected Go-Live Date"
      value: "of_gld"
    }
    allowed_value: {
      label: "Current Expected Go-Live Date"
      value: "current_gld"
    }
    allowed_value: {
      label: "Target Go-Live Date"
      value: "target_gld"
    }
    default_value: "of_gld"
    description: "Select an option to assess Client Readiness (based on OF Expected Go-Live Date, Current Expected Go-Live Date or Target Go-Live Date)."
  }
#}

##################
#------SETS------#
##################

#{

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension_group: expected_go_live_date {
    label: "{% if expected_go_live_date_parameter == 'of_gld' %} OF Expected {% elsif expected_go_live_date_parameter == 'current_gld' %} Current Expected {% else %} Target {% endif %} Go-Live Date"
    description: "{% if expected_go_live_date_parameter == 'of_gld' %} Go-Live date Sales committed to within the Order Form (same as expected_first_payroll_start_date). {% elsif xpected_go_live_date_parameter == 'current_gld' %} Current Expected Go-Live date of the success plan. {% else %} Confirmed Target Go-live Date by Onboarding Team at the start of a project. {% endif %}."
    sql:
    case
      when '{% parameter expected_go_live_date_parameter %}' = 'of_gld' then to_date(${of_expected_go_live_date})
      when '{% parameter expected_go_live_date_parameter %}' = 'current_gld' then to_date(${current_expected_go_live_date})
      when '{% parameter expected_go_live_date_parameter %}' = 'target_gld' then to_date(${target_go_live_date})
    end
    ;;
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
  }

  dimension: is_client_readiness_delay {
    group_label: "Flags"
    label: "Is Client Readiness Delay"
    description: "Flag that determines whether or not the client's not ready for onboarding on time, based on OF Expected Go-Live Date, Current Expected Go-Live Date or Target Go-Live Date (depending on the parameter selected)."
    sql:
    case
      when '{% parameter is_client_readiness_delay_parameter %}' = 'of_gld' then ${is_client_readiness_delay_of_gld}
      when '{% parameter is_client_readiness_delay_parameter %}' = 'current_gld' then ${is_client_readiness_delay_current_gld}
      when '{% parameter is_client_readiness_delay_parameter %}' = 'target_gld' then ${is_client_readiness_delay_target_gld}
    end
    ;;
    type: yesno
    html:
    {% if value == 'Yes' %}
    <p style="color: white; background-color: #F03F3F;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
  }

  dimension: onboarding_days_ {
    group_label: "Metrics"
    label: "Onboarding Days ({% if expected_go_live_date_parameter == 'of_gld' %} OF {% elsif expected_go_live_date_parameter == 'current_gld' %} Current {% else %} Target {% endif %})"
    description: "Number of days between Onboarding Date and {% if expected_go_live_date_parameter == 'of_gld' %} OF Expected {% elsif expected_go_live_date_parameter == 'current_gld' %} Current Expected {% else %} Target {% endif %} Go-Live Date."
    sql:
    case
      when '{% parameter expected_go_live_date_parameter %}' = 'of_gld' then ${onboarding_days_of_gld_}
      when '{% parameter expected_go_live_date_parameter %}' = 'current_gld' then ${onboarding_days_current_gld_}
      when '{% parameter expected_go_live_date_parameter %}' = 'target_gld' then ${onboarding_days_target_gld_}
    end
    ;;
    type: number
    value_format_name: decimal_0
  }
#}

##################
#----MEASURES----#
##################

#{

  measure: count_unique_keys {
    label: "Count Unique Keys"
    description: "Count of unique combinations of Success Plan ID & Product"
    sql: ${unique_key} ;;
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: count_parallel_runs {
    label: "Count Parallel Runs"
    description: "Count of parallel runs associated with the opportunity line item."
    sql: ${count_parallel_runs_} ;;
    type: sum
    value_format_name: decimal_0
  }

  measure: count_cor_contracts_created_within_first_cycle {
    label: "Count COR Contracts Created Within First Cycle"
    description: "Count of shielded IC contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after."
    sql: ${count_cor_contracts_created_within_first_cycle_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_cor_contracts_created {
    label: "Count COR Contracts Created"
    description: "Count of shielded IC contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists)."
    sql: ${count_cor_contracts_created_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_eor_contracts_created_within_first_cycle {
    label: "Count EOR Contracts Created Within First Cycle"
    description: "Count of EOR contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after."
    sql: ${count_eor_contracts_created_within_first_cycle_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_eor_contracts_created {
    label: "Count EOR Contracts Created"
    description: "Count of EOR contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists)."
    sql: ${count_eor_contracts_created_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_ic_contracts_created_within_first_cycle {
    label: "Count IC Contracts Created Within First Cycle"
    description: "Count of non-shielded IC contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after."
    sql: ${count_ic_contracts_created_within_first_cycle_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_ic_contracts_created {
    label: "Count IC Contracts Created"
    description: "Count of non-shielded IC contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists)."
    sql: ${count_ic_contracts_created_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_gp_contracts_created_within_first_cycle {
    label: "Count GP Contracts Created Within First Cycle"
    description: "Count of GP contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after."
    sql: ${count_gp_contracts_created_within_first_cycle_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_gp_contracts_created {
    label: "Count GP Contracts Created"
    description: "Count of GP contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists)."
    sql: ${count_gp_contracts_created_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_peo_contracts_created_within_first_cycle {
    label: "Count PEO Contracts Created Within First Cycle"
    description: "Count of PEO contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after."
    sql: ${count_peo_contracts_created_within_first_cycle_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_peo_contracts_created {
    label: "Count PEO Contracts Created"
    description: "Count of PEO contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists)."
    sql: ${count_peo_contracts_created_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_usp_contracts_created_within_first_cycle {
    label: "Count USP Contracts Created Within First Cycle"
    description: "Count of USP contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after."
    sql: ${count_usp_contracts_created_within_first_cycle_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_usp_contracts_created {
    label: "Count USP Contracts Created"
    description: "Count of USP contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists)."
    sql: ${count_usp_contracts_created_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_total_contracts_created_within_first_cycle {
    label: "Count Total Contracts Created Within First Cycle"
    description: "Count of total COR (SHD), EOR, IC, GP, PEO and USP contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after."
    sql: ${count_total_contracts_created_within_first_cycle_} ;;
    type: sum
    value_format_name: decimal_0
  }

  measure: count_total_contracts_created {
    label: "Count Total Contracts Created"
    description: "Count of COR (SHD), EOR, IC, GP, PEO and USP contracts created, with a Start Date set on the same month as the OF Expected Go-Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists)."
    sql: ${count_total_contracts_created_} ;;
    type: sum
    value_format_name: decimal_0
  }

  measure: onboarding_days_of_gld {
    label: "AVG Onboarding Days (OF GLD)"
    description: "Average number of days between Onboarding Date and OF Expected Go-Live Date."
    sql: ${onboarding_days_of_gld_} ;;
    type: average
    value_format_name: decimal_0
  }

  measure: onboarding_days_current_gld {
    label: "AVG Onboarding Days (Current GLD)"
    description: "Average number of days between Onboarding Date and Current Expected Go-Live Date."
    sql: ${onboarding_days_current_gld_} ;;
    type: average
    value_format_name: decimal_0
  }

  measure: onboarding_days_target_gld {
    label: "AVG Onboarding Days (Target GLD)"
    description: "Average number of days between Onboarding Date and Target Go-Live Date."
    sql: ${onboarding_days_target_gld_} ;;
    type: average
    value_format_name: decimal_0
  }

  measure: onboarding_days {
    label: "AVG Onboarding Days ({% if expected_go_live_date_parameter == 'of_gld' %} OF {% elsif expected_go_live_date_parameter == 'current_gld' %} Current {% else %} Target {% endif %})"
    description: "Average number of days between Onboarding Date and {% if expected_go_live_date_parameter == 'of_gld' %} OF Expected {% elsif expected_go_live_date_parameter == 'current_gld' %} Current Expected {% else %} Target {% endif %} Go-Live Date."
    sql: ${onboarding_days_} ;;
    type: average
    value_format_name: decimal_0
  }
#}

}
