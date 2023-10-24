include: "/looker/views/dbt_deel_payroll_qa/base/payroll_qa_flags.view.lkml"
view: +payroll_qa_flags {

  ############## CUSTOM DIMENSIONS ###################



  ############## MEASURES ###################

  measure: count_contract {
    type: count_distinct
    description: "Number of contracts OIDs with flag"
    sql: ${contract_oid} ;;
  }

  measure: flag_solved {
    type: count
    description: "Number of flags with status SOLVED"
    filters: [flag_status: "solved"]
  }

  measure: flag_overruled {
    type: count
    description: "Number of flags with status OVERRULED"
    filters: [flag_status: "overruled"]
  }

  measure: flag_pending {
    type: count
    description: "Number of flags with status PENDING"
    filters: [flag_status: "pending"]
  }

  measure: daily_active_gp_contracts {
    type: average
    value_format_name: decimal_0
    description: "The total number of daily active GP contracts"
    label: "Daily Active Contracts"
    sql: ${count_daily_active_gp_contracts} ;;
  }

  measure: weekly_active_gp_contracts {
    type: average
    value_format_name: decimal_0
    description: "The total number of weekly active GP contracts"
    label: "Weekly Active Contracts"
    sql: ${count_weekly_active_gp_contracts} ;;
  }

  measure: monthly_active_gp_contracts {
    type: average
    value_format_name: decimal_0
    description: "The total number of monthyl active GP contracts"
    label: "Monthly Active Contracts"
    sql: ${count_monthly_active_gp_contracts} ;;
  }

  measure: daily_active_eor_contracts {
    type: average
    value_format_name: decimal_0
    description: "The total number of daily active EOR contracts excluding internal contracts"
    label: "Daily Active Contracts"
    sql: ${count_daily_active_eor_contracts} ;;
  }

  measure: weekly_active_eor_contracts {
    type: average
    value_format_name: decimal_0
    description: "The total number of weekly active EOR contracts excluding internal contracts"
    label: "Weekly Active Contracts"
    sql: ${count_weekly_active_eor_contracts} ;;
  }

  measure: monthly_active_eor_contracts {
    type: average
    value_format_name: decimal_0
    description: "The total number of monthyl active EOR contracts excluding internal contracts"
    label: "Monthly Active Contracts"
    sql: ${count_monthly_active_eor_contracts} ;;
  }

}
