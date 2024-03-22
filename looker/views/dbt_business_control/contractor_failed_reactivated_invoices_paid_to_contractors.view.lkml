view: contractor_failed_reactivated_invoices_paid_to_contractors {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_business_control.contractor_failed_reactivated_invoices_paid_to_contractors
    -- if prod -- analytics.dbt_business_control.contractor_failed_reactivated_invoices_paid_to_contractors
    ;;

  dimension: automation_rules_name {
    type: string
    sql: ${TABLE}."AUTOMATION_RULES_NAME" ;;
  }

  dimension: child_contractor_name {
    type: string
    group_label: "Child Invoices"
    sql: ${TABLE}."CHILD_CONTRACTOR_NAME" ;;
  }

  dimension: child_invoices_amount {
    type: number
    value_format_name: decimal_2
    group_label: "Child Invoices"
    sql: ${TABLE}."CHILD_INVOICES_AMOUNT" ;;
  }

  dimension: child_invoices_amount_usd {
    type: number
    value_format_name: decimal_2
    group_label: "Child Invoices"
    sql: ${TABLE}."CHILD_INVOICES_AMOUNT_USD" ;;
  }

  dimension: child_invoices_contractor_profile_id {
    type: number
    group_label: "Child Invoices"
    sql: ${TABLE}."CHILD_INVOICES_CONTRACTOR_PROFILE_ID" ;;
  }

  dimension: child_invoices_currency {
    type: string
    group_label: "Child Invoices"
    sql: ${TABLE}."CHILD_INVOICES_CURRENCY" ;;
  }

  dimension: child_invoices_invoice_id {
    type: number
    value_format_name: id
    group_label: "Child Invoices"
    sql: ${TABLE}."CHILD_INVOICES_INVOICE_ID" ;;
  }

  dimension: child_invoices_is_paid_to_contractor {
    type: string
    group_label: "Child Invoices"
    sql: ${TABLE}."CHILD_INVOICES_IS_PAID_TO_CONTRACTOR" ;;
  }

  dimension: child_invoices_status {
    type: string
    group_label: "Child Invoices"
    sql: ${TABLE}."CHILD_INVOICES_STATUS" ;;
  }

  dimension: client_email {
    type: string
    group_label: "Client & Organization"
    sql: ${TABLE}."CLIENT_EMAIL" ;;
  }

  dimension: contract_id {
    type: number
    value_format_name: id
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contract_type_group {
    type: string
    group_label: "Transaction"
    sql: ${TABLE}."CONTRACT_TYPE_GROUP" ;;
  }

  dimension: final_amount {
    type: number
    group_label: "Reactivated Invoices"
    value_format_name: decimal_2
    sql: ${TABLE}."final_amount" ;;
  }

  dimension: final_amount_usd {
    type: number
    group_label: "Reactivated Invoices"
    value_format_name: decimal_2
    sql: ${TABLE}."FINAL_AMOUNT_USD" ;;
  }

  dimension: final_invoice_id {
    type: number
    value_format_name: id
    group_label: "Reactivated Invoices"
    sql: ${TABLE}."FINAL_INVOICE_ID" ;;
  }

  dimension: final_status {
    type: string
    group_label: "Reactivated Invoices"
    sql: ${TABLE}."FINAL_STATUS" ;;
  }

  dimension: invoice_iteration_count {
    type: number
    sql: ${TABLE}."INVOICE_ITERATION_COUNT" ;;
  }

  dimension: is_internal_deel_contractor {
    type: string
    sql: ${TABLE}."IS_INTERNAL_DEEL_CONTRACTOR" ;;
  }

  dimension: is_contractor_blocked {
    type: string
    sql: ${TABLE}."IS_CONTRACTOR_BLOCKED" ;;
  }

  dimension: legal_company_name_clean {
    type: string
    sql: ${TABLE}."LEGAL_COMPANY_NAME_CLEAN" ;;
  }

  dimension: net_position_usd {
    type: number
        value_format_name: decimal_2
    group_label: "Transaction"
    sql: ${TABLE}."NET_POSITION_USD" ;;
  }

  dimension: netx_type {
    type: string
    sql: ${TABLE}."NETX_TYPE" ;;
  }

  dimension: organization_account_name {
    type: string
    group_label: "Client & Organization"
    sql: ${TABLE}."ORGANIZATION_ACCOUNT_NAME" ;;
  }

  dimension: parent_invoices_automation_rule_id {
    type: number
    group_label: "Parent Invoice"
    sql: ${TABLE}."PARENT_INVOICES_AUTOMATION_RULE_ID" ;;
  }

  dimension_group: parent_invoices_created {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."PARENT_INVOICES_CREATED_DATE" ;;
  }

  dimension: days_since_parent_invoice_created_date {
    type: number
    group_label: "Parent Invoice"
    sql: datediff(day, ${parent_invoices_created_date}, current_date());;
  }

  dimension: parent_invoices_invoice_id {
    type: number
    group_label: "Parent Invoice"
    sql: ${TABLE}."PARENT_INVOICES_INVOICE_ID" ;;
  }

  dimension: parent_invoices_paid_date {
    type: string
    group_label: "Parent Invoice"
    sql: ${TABLE}."PARENT_INVOICES_PAID_DATE" ;;
  }

  dimension: parent_invoices_reactivated_invoice_id {
    type: number
    group_label: "Parent Invoice"
    sql: ${TABLE}."PARENT_INVOICES_REACTIVATED_INVOICE_ID" ;;
  }

  dimension: parent_invoices_status {
    type: string
    group_label: "Parent Invoice"
    sql: ${TABLE}."PARENT_INVOICES_STATUS" ;;
  }

  dimension: profile_id {
    type: number
    value_format_name: id
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: standard_deposit_amount_usd {
    type: number
    group_label: "Organization Deposit"
    description: "Total standard deposit (USD) by the organization id"
    value_format_name: decimal_2
    sql: ${TABLE}."STANDARD_DEPOSIT_AMOUNT_USD" ;;
  }

  dimension: shield_deposit_amount_usd {
    type: number
    group_label: "Organization Deposit"
    description: "Total shield deposit (USD) by the organization id"
    value_format_name: decimal_2
    sql: ${TABLE}."SHIELD_DEPOSIT_AMOUNT_USD" ;;
  }

  dimension: total_deposit_net_position_amount_usd {
    type: number
    group_label: "Organization Deposit"
    description: "Total deposit net (USD) by the organization id"
    value_format_name: decimal_2
    sql: ${TABLE}."TOTAL_DEPOSIT_NET_POSITION_AMOUNT_USD" ;;
  }

  dimension: reactivated_amount_usd_l1 {
    type: number
    group_label: "Reactivated Invoices"
    value_format_name: decimal_2
    sql: ${TABLE}."REACTIVATED_AMOUNT_USD_L1" ;;
  }

  dimension: reactivated_amount_usd_l2 {
    type: number
    group_label: "Reactivated Invoices"
    value_format_name: decimal_2
    sql: ${TABLE}."REACTIVATED_AMOUNT_USD_L2" ;;
  }

  dimension: reactivated_amount_usd_l3 {
    type: number
    group_label: "Reactivated Invoices"
    value_format_name: decimal_2
    sql: ${TABLE}."REACTIVATED_AMOUNT_USD_L3" ;;
  }

  dimension: reactivated_amount_usd_l4 {
    type: number
    group_label: "Reactivated Invoices"
    value_format_name: decimal_2
    sql: ${TABLE}."REACTIVATED_AMOUNT_USD_L4" ;;
  }

  dimension: reactivated_amount_usd_l5 {
    type: number
    group_label: "Reactivated Invoices"
    value_format_name: decimal_2
    sql: ${TABLE}."REACTIVATED_AMOUNT_USD_L5" ;;
  }

  dimension: reactivated_invoice_id_l1 {
    type: number
    group_label: "Reactivated Invoices"
    value_format_name: id
    sql: ${TABLE}."REACTIVATED_INVOICE_ID_L1" ;;
  }

  dimension: reactivated_invoice_id_l2 {
    type: number
    group_label: "Reactivated Invoices"
    value_format_name: id
    sql: ${TABLE}."REACTIVATED_INVOICE_ID_L2" ;;
  }

  dimension: reactivated_invoice_id_l3 {
    type: number
    group_label: "Reactivated Invoices"
    value_format_name: id
    sql: ${TABLE}."REACTIVATED_INVOICE_ID_L3" ;;
  }

  dimension: reactivated_invoice_id_l4 {
    type: number
    group_label: "Reactivated Invoices"
    value_format_name: id
    sql: ${TABLE}."REACTIVATED_INVOICE_ID_L4" ;;
  }

  dimension: reactivated_invoice_id_l5 {
    type: number
    value_format_name: id
    group_label: "Reactivated Invoices"
    sql: ${TABLE}."REACTIVATED_INVOICE_ID_L5" ;;
  }

  dimension: reactivated_status_l1 {
    type: string
    group_label: "Reactivated Invoices"
    sql: ${TABLE}."REACTIVATED_STATUS_L1" ;;
  }

  dimension: reactivated_status_l2 {
    type: string
    group_label: "Reactivated Invoices"
    sql: ${TABLE}."REACTIVATED_STATUS_L2" ;;
  }

  dimension: reactivated_status_l3 {
    type: string
    group_label: "Reactivated Invoices"
    sql: ${TABLE}."REACTIVATED_STATUS_L3" ;;
  }

  dimension: reactivated_status_l4 {
    type: string
    group_label: "Reactivated Invoices"
    sql: ${TABLE}."REACTIVATED_STATUS_L4" ;;
  }

  dimension: reactivated_status_l5 {
    type: string
    group_label: "Reactivated Invoices"
    sql: ${TABLE}."REACTIVATED_STATUS_L5" ;;
  }

  dimension: sum_pay_in_usd {
    type: number
    value_format_name: decimal_2
    group_label: "Transaction"
    sql: ${TABLE}."SUM_PAY_IN_USD" ;;
  }

  dimension: sum_pay_out_usd {
    type: number
    # value_format_name: currency_value_format
    value_format_name: decimal_2
    group_label: "Transaction"
    sql: ${TABLE}."SUM_PAY_OUT_USD" ;;
  }

  measure: count {
    type: count
    drill_fields: [child_contractor_name, organization_account_name, automation_rules_name]
  }

  measure: total_pay_out_usd {
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_pay_out_usd} ;;
  }

  measure: total_pay_in_usd {
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_pay_in_usd} ;;
  }

  measure: total_final_amount_usd {
    type: sum
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${final_amount_usd} ;;
  }
}
