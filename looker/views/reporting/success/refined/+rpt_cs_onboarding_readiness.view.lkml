include: "../base/rpt_cs_onboarding_readiness.view.lkml"

view: +rpt_cs_onboarding_readiness {

##################
#---PARAMETERS---#
##################

#{
  parameter: expected_go_live_date_parameter {
    type: unquoted
    allowed_value: {
      label: "Sales Expected Go Live Date"
      value: "sales_gld"
    }
    allowed_value: {
      label: "Current Expected Go Live Date"
      value: "current_gld"
    }
    default_value: "sales_gld"
    description: "Select an option for Go Live Date (based on either the Sales Expected Go Live Date or the Current Expected Go Live Date."
  }

  parameter: is_client_readiness_delay_parameter {
    type: unquoted
    allowed_value: {
      label: "Sales Expected Go Live Date"
      value: "sales_gld"
    }
    allowed_value: {
      label: "Current Expected Go Live Date"
      value: "current_gld"
    }
    default_value: "sales_gld"
    description: "Select an option to assess Client Readiness (based on either the Sales Expected Go Live Date or the Current Expected Go Live Date."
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
    label: "Expected Go Live Date"
    description: "Expected go-live date of the success plan."
    sql:
    case
      when '{% parameter expected_go_live_date_parameter %}' = 'sales_gld' then to_date(${sales_expected_go_live_date})
      when '{% parameter expected_go_live_date_parameter %}' = 'current_gld' then to_date(${current_expected_go_live_date})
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
    description: "Flag that determines whether or not the client's not ready for onboarding on time, based on either the Sales Expected Go Live Date or the Current Expected Go Live Date (depending on the parameter selected)."
    sql:
    case
      when '{% parameter is_client_readiness_delay_parameter %}' = 'sales_gld' then ${is_client_readiness_delay_sales_gld}
      when '{% parameter is_client_readiness_delay_parameter %}' = 'current_gld' then ${is_client_readiness_delay_current_gld}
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

  measure: count_cor_contracts_created_within_first_cycle {
    label: "Count COR Contracts Created Within First Cycle"
    description: "Count of shielded IC contracts created, with a Start Date set on the same month as the Sales Expected Go Live Date for the Success Plan or after."
    sql: ${count_cor_contracts_created_within_first_cycle_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_cor_contracts_created {
    label: "Count COR Contracts Created"
    description: "Count of shielded IC contracts created, with a Start Date set on the same month as the Sales Expected Go Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists)."
    sql: ${count_cor_contracts_created_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_eor_contracts_created_within_first_cycle {
    label: "Count EOR Contracts Created Within First Cycle"
    description: "Count of EOR contracts created, with a Start Date set on the same month as the Sales Expected Go Live Date for the Success Plan or after."
    sql: ${count_eor_contracts_created_within_first_cycle_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_eor_contracts_created {
    label: "Count EOR Contracts Created"
    description: "Count of EOR contracts created, with a Start Date set on the same month as the Sales Expected Go Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists)."
    sql: ${count_eor_contracts_created_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_ic_contracts_created_within_first_cycle {
    label: "Count IC Contracts Created Within First Cycle"
    description: "Count of non-shielded IC contracts created, with a Start Date set on the same month as the Sales Expected Go Live Date for the Success Plan or after."
    sql: ${count_ic_contracts_created_within_first_cycle_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_ic_contracts_created {
    label: "Count IC Contracts Created"
    description: "Count of non-shielded IC contracts created, with a Start Date set on the same month as the Sales Expected Go Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists)."
    sql: ${count_ic_contracts_created_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_gp_contracts_created_within_first_cycle {
    label: "Count GP Contracts Created Within First Cycle"
    description: "Count of GP contracts created, with a Start Date set on the same month as the Sales Expected Go Live Date for the Success Plan or after."
    sql: ${count_gp_contracts_created_within_first_cycle_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_gp_contracts_created {
    label: "Count GP Contracts Created"
    description: "Count of GP contracts created, with a Start Date set on the same month as the Sales Expected Go Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists)."
    sql: ${count_gp_contracts_created_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_peo_contracts_created_within_first_cycle {
    label: "Count PEO Contracts Created Within First Cycle"
    description: "Count of PEO contracts created, with a Start Date set on the same month as the Sales Expected Go Live Date for the Success Plan or after."
    sql: ${count_peo_contracts_created_within_first_cycle_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_peo_contracts_created {
    label: "Count PEO Contracts Created"
    description: "Count of PEO contracts created, with a Start Date set on the same month as the Sales Expected Go Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists)."
    sql: ${count_peo_contracts_created_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_usp_contracts_created_within_first_cycle {
    label: "Count USP Contracts Created Within First Cycle"
    description: "Count of USP contracts created, with a Start Date set on the same month as the Sales Expected Go Live Date for the Success Plan or after."
    sql: ${count_usp_contracts_created_within_first_cycle_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_usp_contracts_created {
    label: "Count USP Contracts Created"
    description: "Count of USP contracts created, with a Start Date set on the same month as the Sales Expected Go Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists)."
    sql: ${count_usp_contracts_created_} ;;
    type: sum
    value_format_name: decimal_0
    hidden: yes
  }

  measure: count_total_contracts_created_within_first_cycle {
    label: "Count Total Contracts Created Within First Cycle"
    description: "Count of total COR (SHD), EOR, IC, GP, PEO and USP contracts created, with a Start Date set on the same month as the Sales Expected Go Live Date for the Success Plan or after."
    sql: ${count_total_contracts_created_within_first_cycle_} ;;
    type: sum
    value_format_name: decimal_0
  }

  measure: count_total_contracts_created {
    label: "Count Total Contracts Created"
    description: "Count of COR (SHD), EOR, IC, GP, PEO and USP contracts created, with a Start Date set on the same month as the Sales Expected Go Live Date for the Success Plan or after, and before the Success Plan Closed Date (if it exists)."
    sql: ${count_total_contracts_created_} ;;
    type: sum
    value_format_name: decimal_0
  }

#}

}
