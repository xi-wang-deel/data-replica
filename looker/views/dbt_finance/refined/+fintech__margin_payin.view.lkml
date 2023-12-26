include: "/looker/views/dbt_finance/base/fintech__margin_payin.view.lkml"

view: +fintech__margin_payin {

##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2023-11-08
## Updated date: 2023-11-08


##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{
  set: detail {
    fields: [
      payin_id,
      invoice_id,
      client_profile_id,
      organization_id,
      financial_account_id,
      financial_transaction_id,
      netsuite_journal_entry_id,
      reconciliation_id,
      type,
      currency,
      name,
      amount_usd
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: diff_paid_at_and_current_date{
    type: number
    group_label: " Calculated Fields"
    label: "Diff: Paid Date - Current Date"
    description: "difference between the paid date and the current date"
    sql: datediff(day, ${paid_date}, current_date()) ;;
  }
#}

#################
#--- MEASURES ---#
#################

#{

  #### General ####

  #{
  measure: count_transactions {
    type: count_distinct
    sql: ${payin_id} ;;
  }

  #}

  ####  LC ####
  #{
  measure: sum_amount {
    type:  sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${amount};;
  }
  measure: sum_deel_fee  {
    type:  sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${deel_fee};;
  }
  measure: sum_fintech_margin  {
    type:  sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${fintech_margin};;
  }
  measure: sum_fintech_revenue  {
    type:  sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${fintech_revenue};;
  }
  measure: sum_fx_payin_spread {
    type:  sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${fx_payin_spread};;
  }
  measure: sum_payin_provider_fixed_revenue {
    type:  sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${payin_provider_fixed_revenue};;
  }
  measure: sum_payment_amount {
    type:  sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${payment_amount};;
  }
  measure: sum_payment_fees_revenue {
    type:  sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${payment_fees_revenue};;
  }
  measure: sum_provider_variable_revenue {
    type:  sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${provider_variable_revenue};;
  }
  measure: sum_service_fees_revenue {
    type:  sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${service_fees_revenue};;
  }
  measure: sum_shield_revenue {
    type:  sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${shield_revenue};;
  }
  measure: sum_total_cashin {
    type:  sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${total_cashin};;
  }
  measure: sum_total_fees {
    type:  sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${total_fees};;
  }
  #}

  ####  USD ####
  #{
  measure: sum_amount_usd {
    type:  sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${amount_usd};;
  }
  measure: sum_deel_fee_usd {
    type:  sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${deel_fee_usd};;
  }
  measure: sum_fintech_margin_usd {
    type:  sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${fintech_margin_usd};;
  }
  measure: sum_fintech_revenue_usd {
    type:  sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${fintech_revenue_usd};;
  }
  measure: sum_fx_payin_spread_usd {
    type:  sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${fx_payin_spread_usd};;
  }
  measure: sum_payin_provider_fixed_revenue_usd {
    type:  sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${payin_provider_fixed_revenue_usd};;
  }
  measure: sum_payment_amount_usd {
    type:  sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${payment_amount_usd};;
  }
  measure: sum_payment_fees_revenue_usd {
    type:  sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${payment_fees_revenue_usd};;
  }
  measure: sum_provider_variable_revenue_usd {
    type:  sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${provider_variable_revenue_usd};;
  }
  measure: sum_service_fees_revenue_usd {
    type:  sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${service_fees_revenue_usd};;
  }
  measure: sum_shield_revenue_usd {
    type:  sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${shield_revenue_usd};;
  }
  measure: sum_total_cashin_usd {
    type:  sum
        group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${total_cashin_usd};;
  }
  measure: sum_total_fees_usd {
    type:  sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${total_fees_usd};;
  }
  #}

  ####  "Paid payin" #### --
  #{
  measure: total_payin_status_paid {
    type:  count_distinct
    group_label: "Paid payin"
    label: "Total Payin - Status Paid"
    description: "status = paid"
    value_format_name: decimal_0
    sql: case when ${status} = 'paid' then ${payin_id} end;;
  }
  measure: total_payin_status_paid_without_tms_transaction {
    type:  count_distinct
    group_label: "Paid payin"
    label: "Total payin - Status Paid without tms transaction"
    description: "status = paid and AND is_paired_tms_transaction = FALSE"
    value_format_name: decimal_0
    sql: case when ${status} = 'paid' and ${is_paired_tms_transaction} = FALSE then ${payin_id} end;;
  }
  measure: percent_without_tms_transaction_total_paid {
    type:  number
    group_label: "Paid payin"
    label: "Percent without tms transaction - total paid"
    value_format_name: percent_2
    sql: div0(${total_payin_status_paid_without_tms_transaction},${total_payin_status_paid}) ;;
  }
  #}

  #### Paired ####
  #{
  measure: count_paired_tms_transaction {
    type:  count_distinct
    group_label: "TMS Paired"
    value_format_name: decimal_0
    description: "count distinct ${is_paired_tms_transaction} = 'Yes'"
    sql: case when ${is_paired_tms_transaction} = 'Yes' then ${payin_id} end;;
  }
  measure: count_not_paired_tms_transaction {
    type:  count_distinct
        group_label: "TMS Paired"
    value_format_name: decimal_0
    description: "Count distinct ${is_paired_tms_transaction} = 'No'"
    sql: case when ${is_paired_tms_transaction} = 'No' then ${payin_id} end;;
  }
  measure: pct_paired_tms_transaction {
    group_label: "TMS Paired"
    value_format_name: percent_2
    description: "DIV0(${count_paired_tms_transaction},${count_transactions})"
    sql: DIV0(${count_paired_tms_transaction},${count_transactions});;
  }
  measure: pct_not_paired_tms_transaction {
    group_label: "TMS Paired"
    value_format_name: percent_2
    description: "DIV0(${count_not_paired_tms_transaction},${count_transactions})"
    sql: DIV0(${count_not_paired_tms_transaction},${count_transactions});;
  }
  #}

  #### reconciliation ####
  #{
  measure: sum_abs_fintech_revenue_reconciliation {
    type:  sum
    group_label: "Reconciliation"
    value_format_name: decimal_0
    description: "Sum abs(${fintech_revenue_reconciliation})"
    sql: abs(${fintech_revenue_reconciliation});;
  }
  measure: sum_abs_fintech_cost_reconciliation {
    type:  sum
    group_label: "Reconciliation"
    value_format_name: decimal_0
    description: "Sum abs(${fintech_cost_reconciliation})"
    sql: abs(${fintech_cost_reconciliation});;
  }
  measure: sum_abs_fintech_cost_reconciliation_usd {
    type:  sum
    group_label: "Reconciliation"
    value_format_name: decimal_0
    description: "Sum abs(${fintech_cost_reconciliation_usd})"
    sql: abs(${fintech_cost_reconciliation_usd});;
  }
  measure: count_fintech_revenue_reconciliation_not_zero {
    group_label: "Reconciliation"
    value_format_name: decimal_0
    description: "${count_transactions} - ${fintech_revenue_reconciliation_zero}"
    sql: ${count_transactions} - ${count_fintech_revenue_reconciliation_zero};;
  }
  measure: count_fintech_revenue_reconciliation_less_than_1 {
    type:  count_distinct
    group_label: "Reconciliation"
    value_format_name: decimal_0
    description: "count_distinct abs(${fintech_revenue_reconciliation}) < 1"
    sql: case when abs(${fintech_revenue_reconciliation}) < 1 then ${payin_id} end;;
  }
  measure: count_fintech_revenue_reconciliation_higher_than_1 {
    group_label: "Reconciliation"
    value_format_name: decimal_0
    description: "${count_transactions} - ${count_fintech_revenue_reconciliation_less_than_1}"
    sql: ${count_transactions} - ${count_fintech_revenue_reconciliation_less_than_1};;
  }

  measure: count_fintech_cost_reconciliation_than_1 {
    type:  count_distinct
    group_label: "Reconciliation"
    value_format_name: decimal_0
    description: "count_distinct abs(${fintech_cost_reconciliation}) < 1"
    sql: case when abs(${fintech_cost_reconciliation}) < 1 then ${payin_id} end;;
  }
  measure: count_fintech_revenue_reconciliation_zero {
    type:  count_distinct
    group_label: "Reconciliation"
    description: "count_distinct fintech_revenue_reconciliation = 0"
    value_format_name: decimal_0
    sql: case when ${fintech_revenue_reconciliation} = 0 then ${payin_id} end;;
  }
  measure: pct_fintech_revenue_reconciliation_zero {
    group_label: "Reconciliation"
    value_format_name: percent_2
    description: "DIV0(${fintech_revenue_reconciliation_zero},${count_transactions})"
    sql: DIV0(${count_fintech_revenue_reconciliation_zero},${count_transactions});;
  }
  measure: pct_fintech_revenue_reconciliation_less_than_1 {
    group_label: "Reconciliation"
    value_format_name: percent_2
    description: "DIV0(${count_fintech_revenue_reconciliation_less_than_1},${count_transactions})"
    sql: DIV0(${count_fintech_revenue_reconciliation_less_than_1},${count_transactions});;
  }

  measure: pct_fintech_cost_reconciliation_less_than_1 {
    group_label: "Reconciliation"
    value_format_name: percent_2
    description: "DIV0(${count_fintech_cost_reconciliation_than_1},${count_transactions})"
    sql: DIV0(${count_fintech_cost_reconciliation_than_1},${count_transactions});;
  }
  #}
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
