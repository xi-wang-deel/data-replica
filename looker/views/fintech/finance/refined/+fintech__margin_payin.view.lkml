include: "../base/fintech__margin_payin.view.lkml"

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
  parameter: payin_parameter_filter {
    description: "filter for payin_parameter to be able to change between: provider, financial account name, payment method"
    type: string
    allowed_value: { value: "provider" }
    allowed_value: { value: "financial account name" }
    allowed_value: { value: "payment method" }
    allowed_value: { value: "fintech invoice payment status" }
  }

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_paid_at {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN ${paid_date}
    WHEN {% parameter timeframe_picker %} = 'Week' THEN ${paid_week}
    WHEN {% parameter timeframe_picker %} = 'Month' THEN ${paid_month}
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${paid_quarter}
    END ;;
  }

  dimension: payin_parameter {
    type: string
    description: "Use the payin_parameter_filter to be able to change between: provider, financial account name, payment method"
    sql:
    CASE
      WHEN {% parameter payin_parameter_filter %} = 'provider' THEN ${provider}
      WHEN {% parameter payin_parameter_filter %} = 'financial account name' THEN ${name}
      WHEN {% parameter payin_parameter_filter %} = 'payment method' THEN ${payment_method}
      WHEN {% parameter payin_parameter_filter %} = 'fintech invoice payment status' THEN ${fintech_invoice_payment_status}

    END ;;
  }

  ## NS PnL ##

  parameter: pnl_from_date {
    type: date
    group_label: " PnL Filter"
    label: "PnL From date (>=)"
    description: "Use this field to select the PnL from date"
  }

  parameter: pnl_to_date {
    type: date
    group_label: " PnL Filter"
    label: "PnL to date (<)"
    description: "Use this field to select the PnL to date"
  }

  dimension: is_pnl {
    type: yesno
    group_label: " PnL Filter"
    sql:
      ${paid_date} >= {% parameter pnl_from_date %}
      and ${paid_date} < {% parameter pnl_to_date %}
    ;;
    description: "Use this field to select the PnL as of date"
  }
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
    group_label: "Count"
    type: count_distinct
    sql: ${payin_id} ;;
  }
  measure: count_invoices {
    type: count_distinct
    group_label: "Count"
    description: "Count Invoices"
    sql: ${invoice_id} ;;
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
  measure: sum_net_tms_cashin {
    type:  sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${net_tms_cashin};;
  }
  measure: sum_tms_fees {
    type:  sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${tms_fees};;
  }
  measure: sum_payment_from_client_balance {
    type: sum
    group_label: "Local Currency Sum"
    value_format_name: currency_value_format
    sql: ${payment_from_client_balance_usd};;
  }
  measure: sum_overpayment_from_client_balance {
    type:  sum
    group_label: "Local Currency Sum"
    value_format_name: currency_value_format
    sql: ${overpayment_from_client_balance};;
  }
  measure: sum_fee_credit_applied {
    type:  sum
    group_label: "Local Currency Sum"
    value_format_name: currency_value_format
    sql: ${fee_credit_applied};;
  }
  measure: sum_net_payment_amount {
    type:  sum
    group_label: "Local Currency Sum"
    value_format_name: currency_value_format
    sql: ${net_payment_amount};;
  }
  measure: pct_fintech_margin {
    type:  number
    group_label: "Local Currency Sum"
    value_format_name: percent_1
    sql: DIV0(${sum_fintech_margin}, ${sum_fintech_revenue});;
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
  measure: sum_fintech_fx_shield_revenue_usd {
    type:  sum
    group_label: "USD Sum"
    description: "FX fintech revenue generated by deel shield (payment_method = internal) invoices."
    value_format_name: currency_value_format
    sql: ${fintech_fx_shield_revenue_usd};;
  }
  measure: sum_shield_revenue_usd {
    type:  sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${shield_revenue_usd};;
  }
  measure: sum_net_tms_cashin_usd {
    type:  sum
        group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${net_tms_cashin_usd};;
  }
  measure: sum_tms_fees_usd {
    type:  sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${tms_fees_usd};;
  }
  measure: sum_payment_from_client_balance_usd {
    type: sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${payment_from_client_balance_usd};;
  }
  measure: sum_overpayment_from_client_balance_usd {
    type:  sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${overpayment_from_client_balance_usd};;
  }
  measure: sum_fee_credit_applied_usd {
    type:  sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${fee_credit_applied_usd};;
  }
  measure: sum_net_payment_amount_usd {
    type:  sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${net_payment_amount_usd};;
  }
  measure: pct_fintech_margin_usd {
    type:  number
    group_label: "USD Sum"
    value_format_name: percent_1
    sql: DIV0(${sum_fintech_margin_usd}, ${sum_fintech_revenue_usd});;
  }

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
    type: number
    group_label: "TMS Paired"
    value_format_name: percent_2
    description: "DIV0(${count_paired_tms_transaction},${count_transactions})"
    sql: DIV0(${count_paired_tms_transaction},${count_transactions});;
  }
  measure: pct_not_paired_tms_transaction {
    type: number
    group_label: "TMS Paired"
    value_format_name: percent_2
    description: "DIV0(${count_not_paired_tms_transaction},${count_transactions})"
    sql: DIV0(${count_not_paired_tms_transaction},${count_transactions});;
  }
  #}

  #### per invoice metrics ####
  #{
  measure: fintech_revenue_usd_per_invoice {
    type: number
    group_label: "USD - Per Invoice"
    value_format_name: currency_value_format
    description: "fintech_revenue_usd / count_invoices"
    sql: DIV0(${sum_fintech_revenue_usd},${count_invoices});;
  }
  measure: gmv_per_invoice {
    type: number
    group_label: "USD - Per Invoice"
    value_format_name: currency_value_format
    description: "fintech_revenue_usd / count_invoices"
    sql: DIV0(${sum_payment_amount_usd},${count_invoices});;
  }
  #}
  #### revenue to GMV ####
  #{
  measure: total_revenue_to_gmv_in_usd {
    type: number
    group_label: "Revenue to GMV USD"
    label:: "Total Revenue to GMV in USD"
    description: "Amount of revenue in USD per GMV (sum_payment_amount_usd)"
    value_format: "$0.00000"
    sql: div0(${sum_fintech_revenue_usd}, ${sum_payment_amount_usd});;
  }
  measure: pct_revenue_to_gmv {
    type: number
    group_label: "Percentage - USD"
    label:: "Pct Revenue to GMV"
    description: "Fintech_revenue_usd / sum_payment_amount_usd"
    value_format_name: percent_2
    sql: ${total_revenue_to_gmv_in_usd};;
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

  measure: data_freshness {
    type: min
    group_label: "Metadata"
    description: "Data freshness calculated based on the most recent Fivetran sync time, in hours"
    value_format_name: decimal_1
    sql: datediff(minute, ${TABLE}._fivetran_synced, CURRENT_TIMESTAMP()) / 60 ;;
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
