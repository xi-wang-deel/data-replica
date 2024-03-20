include: "/looker/views/dbt_payroll/payroll/base/payroll_qa_flags.view.lkml"
view: +payroll_qa_flags {

  ############## CUSTOM DIMENSIONS ###################

  dimension: is_created_date_after_lock_date {
    type: yesno
    label: "Is Created Date after Lock Date"
    description: "True if the flag creation date is on or after the lock date"
    sql: iff(datediff("day", ${lock_date_date}, ${created_at_date})>0, true, false) ;;
  }

  ############## MEASURES ###################

  measure: count_contract {
    type: count_distinct
    description: "Number of contracts OIDs with flag"
    sql: ${contract_oid} ;;
  }

  measure: count_flag_eor {
    type: count
    description: "Number of flags for EOR contracts"
    filters: [contract_type: "eor"]
  }

  measure: count_flag_gp {
    type: count
    description: "Number of flags for GP contracts"
    filters: [contract_type: "gp"]
  }

  measure: flag_solved {
    type: count
    group_label: "Flag Status Measures"
    description: "Number of flags with status SOLVED"
    filters: [flag_status: "solved"]
  }

  measure: flag_overruled {
    type: count
    group_label: "Flag Status Measures"
    description: "Number of flags with status OVERRULED"
    filters: [flag_status: "overruled"]
  }

  measure: flag_pending {
    type: count
    group_label: "Flag Status Measures"
    description: "Number of flags with status PENDING"
    filters: [flag_status: "pending"]
  }

  measure: daily_active_gp_contracts {
    type: average
    label: "Daily Active GP Contracts"
    group_label: "GP and EOR Measures"
    value_format_name: decimal_0
    description: "The total number of daily active GP contracts. This measure only works with daily date fields together"
    sql: ${count_daily_active_gp_contracts} ;;
  }

  measure: weekly_active_gp_contracts {
    type: average
    label: "Weekly Active GP Contracts"
    group_label: "GP and EOR Measures"
    value_format_name: decimal_0
    description: "The total number of weekly active GP contracts. This measure only works with weekly date fields together"
    sql: ${count_weekly_active_gp_contracts} ;;
  }

  measure: monthly_active_gp_contracts {
    type: average
    label: "Monthly Active GP Contracts"
    group_label: "GP and EOR Measures"
    value_format_name: decimal_0
    description: "The total number of monthyl active GP contracts. This measure only works with monthly date fields together"
    sql: ${count_monthly_active_gp_contracts} ;;
  }

  measure: daily_active_eor_contracts {
    type: average
    label: "Daily Active EOR Contracts"
    group_label: "GP and EOR Measures"
    value_format_name: decimal_0
    description: "The total number of daily active EOR contracts excluding internal contracts. This measure only works with daily date fields together"
    sql: ${count_daily_active_eor_contracts} ;;
  }

  measure: weekly_active_eor_contracts {
    type: average
    label: "Weekly Active EOR Contracts"
    group_label: "GP and EOR Measures"
    value_format_name: decimal_0
    description: "The total number of weekly active EOR contracts excluding internal contracts. This measure only works with weekly date fields together"
    sql: ${count_weekly_active_eor_contracts} ;;
  }

  measure: monthly_active_eor_contracts {
    type: average
    label: "Monthly Active EOR Contracts"
    group_label: "GP and EOR Measures"
    value_format_name: decimal_0
    description: "The total number of monthyl active EOR contracts excluding internal contracts. This measure only works with monthly date fields together"
    sql: ${count_monthly_active_eor_contracts} ;;
  }

  measure: daily_active_gp_contracts_by_country {
    type: average
    label: "Daily Active GP Contracts by Country"
    group_label: "GP and EOR Measures"
    value_format_name: decimal_0
    description: "The total number of daily active GP contracts. This measure only works with daily date fields and country together"
    sql: ${count_daily_active_gp_contracts_by_country} ;;
  }

  measure: weekly_active_gp_contracts_by_country {
    type: average
    label: "Weekly Active GP Contracts by Country"
    group_label: "GP and EOR Measures"
    value_format_name: decimal_0
    description: "The total number of weekly active GP contracts. This measure only works with weekly date fields and country together"
    sql: ${count_weekly_active_gp_contracts_by_country} ;;
  }

  measure: monthly_active_gp_contracts_by_country {
    type: average
    label: "Monthly Active GP Contracts by Country"
    group_label: "GP and EOR Measures"
    value_format_name: decimal_0
    description: "The total number of monthyl active GP contracts. This measure only works with monthly date fields and country together"
    sql: ${count_monthly_active_gp_contracts_by_country} ;;
  }

  measure: daily_active_eor_contracts_by_country {
    type: average
    label: "Daily Active EOR Contracts by Country"
    group_label: "GP and EOR Measures"
    value_format_name: decimal_0
    description: "The total number of daily active EOR contracts excluding internal contracts. This measure only works with daily date fields and country together"
    sql: ${count_daily_active_eor_contracts_by_country} ;;
  }

  measure: weekly_active_eor_contracts_by_country {
    type: average
    label: "Weekly Active EOR Contracts by Country"
    group_label: "GP and EOR Measures"
    value_format_name: decimal_0
    description: "The total number of weekly active EOR contracts excluding internal contracts. This measure only works with weekly date fields and country together"
    sql: ${count_weekly_active_eor_contracts_by_country} ;;
  }

  measure: monthly_active_eor_contracts_by_country {
    type: average
    label: "Monthly Active EOR Contracts by Country"
    group_label: "GP and EOR Measures"
    value_format_name: decimal_0
    description: "The total number of monthyl active EOR contracts excluding internal contracts. This measure only works with monthly date fields and country together"
    sql: ${count_monthly_active_eor_contracts_by_country} ;;
  }

}
