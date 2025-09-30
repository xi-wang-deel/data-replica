view: reconciliation_g2n_payroll {
  sql_table_name:
  -- if dev -- dev_analytics.accounting.reconciliation_g2n_payroll
  -- if prod -- analytics.accounting.reconciliation_g2n_payroll
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Mariia Khafizova ;;
## Created date: 2025-09-18 ;;
## Updated date: 2025-09-30 ;;
## Description: G2N payroll reconciliation with netsuite. ;;

#}

############
#---SETS---#
############

#{

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.unique_key ;;
    primary_key: yes
    description: "Table unique key"
  }

  dimension: g2n_report_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.g2n_report_id ;;
    value_format_name: decimal_0
    description: "Reference to g2n report database"
  }

  dimension: client_legal_entity_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.client_legal_entity_id ;;
    value_format_name: decimal_0
    description: "ID of the client legal entity from G2N"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "Name of the legal entity"
  }

  dimension: transaction_subsidiary_name {
    type: string
    sql: ${TABLE}.transaction_subsidiary_name ;;
    description: "Name of the subsidiary where the transaction was recorded"
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "2 letter country code"
  }

  dimension: country_name {
    type: string
    sql: ${TABLE}.country_name ;;
    description: "Name of the country, to be used for reporting"
  }

  dimension: data_source {
    type: string
    sql: ${TABLE}.data_source ;;
    description: "Union source: Netsuite or G2N"
  }

  dimension: gross_pay {
    type: number
    group_label: "G2N amounts"
    sql: ${TABLE}.gross_pay ;;
    label: "Gross pay"
    value_format_name: decimal_2
    description: "Total amount of money earned by an employee before any deductions"
  }

  dimension: er_contribution {
    type: number
    group_label: "G2N amounts"
    sql: ${TABLE}.er_contribution ;;
    label: "Employer contribution"
    value_format_name: decimal_2
    description: "Amount paid by the employer towards benefits in addition to the employee's regular salary"
  }

  dimension: ee_contribution {
    type: number
    group_label: "G2N amounts"
    sql: ${TABLE}.ee_contribution ;;
    label: "Employee contribution"
    value_format_name: decimal_2
    description: "Employee contribution: sum across contribution fields beginning with the name 'EE -'"
  }

  dimension: sc_amount_net_payroll_liability {
    type: number
    group_label: "Netsuite amounts"
    sql: ${TABLE}.sc_amount_net_payroll_liability ;;
    value_format_name: decimal_2
    description: "Subsidiary_currency_amount for accounts in Net Payroll Liability group"
  }

  dimension: sc_amount_payroll_contributions_liability {
    type: number
    group_label: "Netsuite amounts"
    sql: ${TABLE}.sc_amount_payroll_contributions_liability ;;
    value_format_name: decimal_2
    description: "Subsidiary_currency_amount for accounts in Payroll Contributions liability group"
  }

  dimension: sc_amount_er_contributions_pl {
    type: number
    group_label: "Netsuite amounts"
    sql: ${TABLE}.sc_amount_er_contributions_pl ;;
    value_format_name: decimal_2
    description: "Subsidiary_currency_amount for accounts in ER Contributions PL group"
  }

  dimension: sc_amount_gross_salary_pl {
    type: number
    group_label: "Netsuite amounts"
    sql: ${TABLE}.sc_amount_gross_salary_pl ;;
    value_format_name: decimal_2
    description: "Subsidiary_currency_amount for accounts in Gross Salary PL group"
  }

  dimension: sc_amount_other {
    type: number
    group_label: "Netsuite amounts"
    sql: ${TABLE}.sc_amount_other ;;
    value_format_name: decimal_2
    description: "Subsidiary_currency_amount for accounts that don't belong to the 4 payroll groups"
  }

  dimension: to_deduct_balancing_figure_net_payroll {
    type: number
    group_label: "Netsuite amounts"
    sql: ${TABLE}.to_deduct_balancing_figure_net_payroll ;;
    value_format_name: decimal_2
    description: "Netsuite data: sum of subsidiary_currency_amount payments for Net Payroll"
  }

  dimension: to_deduct_balancing_figure_payroll_contributions {
    type: number
    group_label: "Netsuite amounts"
    sql: ${TABLE}.to_deduct_balancing_figure_payroll_contributions ;;
    value_format_name: decimal_2
    description: "Netsuite data: sum of subsidiary_currency_amount payments for Payroll Contributions"
  }

  dimension: sc_running_total_net_payroll_liability {
    type: number
    group_label: "Netsuite amounts"
    sql: ${TABLE}.sc_running_total_net_payroll_liability ;;
    value_format_name: decimal_2
    description: "Running sum of subsidiary_currency_amount for accounts in Net Payroll Liability group"
  }

  dimension: sc_running_total_payroll_contributions_liability {
    type: number
    group_label: "Netsuite amounts"
    sql: ${TABLE}.sc_running_total_payroll_contributions_liability ;;
    value_format_name: decimal_2
    description: "Running sum of subsidiary_currency_amount for accounts in Payroll Contributions liability group"
  }

  dimension: lag_sc_running_total_net_payroll_liability {
    type: number
    group_label: "Netsuite amounts"
    sql: ${TABLE}.lag_sc_running_total_net_payroll_liability ;;
    value_format_name: decimal_2
    description: "Running sum of subsidiary_currency_amount for accounts in Net Payroll Liability group at the end of previous month"
  }

  dimension: lag_sc_running_total_payroll_contributions_liability {
    type: number
    group_label: "Netsuite amounts"
    sql: ${TABLE}.lag_sc_running_total_payroll_contributions_liability ;;
    value_format_name: decimal_2
    description: "Running sum of subsidiary_currency_amount for accounts in Payroll Contributions liability group at the end of previous month"
  }

  dimension_group: report {
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.report_month ;;
    description: "Month of G2N report created_at / Netsuite transaction_date"
  }
#}

##################
#--- MEASURES ---#
##################

#{

#}

}
