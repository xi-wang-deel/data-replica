include: "/looker/views/dbt_finance/base/contractor_withdrawals_fintech_margin.view.lkml"

view: +contractor_withdrawals_fintech_margin {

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
  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }
  parameter: mtd_parameter {
    label: "MTD parameter"
    description: "Use it with mtd_filter to select which date to month to date"
    type: string
    allowed_value: { value: "Cards Transaction Created Date" }
    allowed_value: { value: "Payment Created Date" }
    allowed_value: { value: "Tms Transaction Date" }
    allowed_value: { value: "Withdrawal Created Date" }
    allowed_value: { value: "Withdrawal Paid Date" }
    default_value: "Withdrawal Paid Date"
  }
#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: diff_created_at_and_current_date{
    type: number
    group_label: "Calculated Fields"
    label: "Diff: Created Date - Current Date"
    description: "difference between the created date and the current date"
    sql: datediff(day, ${withdrawal_created_at_date}, current_date()) ;;
  }

  dimension: has_fintech_revenue{
    type: yesno
    group_label: "Booleans"
    description: "iff(${fintech_revenue_usd} is null or ${fintech_revenue_usd} = 0, false, true)"
    sql: iff(${fintech_revenue_usd} is null or ${fintech_revenue_usd} = 0, false, true) ;;
  }

  dimension: mtd_filter{
    type: yesno
    group_label: "Booleans"
    description: "Filter measures to be month to date. Use it with the `mtd parameter` to select which date you'd like to filter MTD"
    sql:
      case
        when {% parameter mtd_parameter %} = 'Cards Transaction Created Date' then ${cards_transaction_created_day_of_month} <= extract(day from current_date())
        when {% parameter mtd_parameter %} = 'Payment Created Date' then ${payment_created_day_of_month} <= extract(day from current_date())
        when {% parameter mtd_parameter %} = 'Tms Transaction Date' then ${tms_transaction_day_of_month} <= extract(day from current_date())
        when {% parameter mtd_parameter %} = 'Withdrawal Created Date' then ${withdrawal_created_at_day_of_month} <= extract(day from current_date())
        when {% parameter mtd_parameter %} = 'Withdrawal Paid Date' then ${withdrawal_paid_day_of_month} <= extract(day from current_date())
      end;;
  }

  dimension: dynamic_timeframe_payment_created {
    group_label: " Dynamic timeframes"
    type: string
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' then ${payment_created_date}
        when {% parameter timeframe_picker %} = 'Week' then ${payment_created_week}
        when {% parameter timeframe_picker %} = 'Month' then ${payment_created_month}
        when {% parameter timeframe_picker %} = 'Quarter' then ${payment_created_quarter}
      end ;;
  }
  dimension: dynamic_timeframe_tms_transaction {
    group_label: " Dynamic timeframes"
    type: string
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' then ${tms_transaction_date}
        when {% parameter timeframe_picker %} = 'Week' then ${tms_transaction_week}
        when {% parameter timeframe_picker %} = 'Month' then ${tms_transaction_month}
        when {% parameter timeframe_picker %} = 'Quarter' then ${tms_transaction_quarter}
      end ;;
  }
  dimension: is_initial_and_final_currency_the_same{
    type: yesno
    group_label: "Booleans"
    description: "${initial_withdrawal_currency} = ${final_withdrawal_currency}"
    sql: ${initial_withdrawal_currency} = ${final_withdrawal_currency} ;;
  }

  dimension: abs_fintech_revenue_reconciliation_usd {
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    description: "Abs Revenue reconciliation calculation, initial_withdrawal_amount_usd - final_withdrawal_amount_usd - fintech_revenue_usd."
    sql: abs(${fintech_revenue_reconciliation_usd}) ;;
  }

  dimension: pct_fintech_revenue_reconciliation_usd {
    group_label: " USD"
    type: number
    value_format_name: percent_2
    description: "${abs_fintech_revenue_reconciliation_usd} / ${initial_withdrawal_amount_usd}"
    sql: ${abs_fintech_revenue_reconciliation_usd} / ${initial_withdrawal_amount_usd};;
  }

  dimension: abs_fintech_cost_reconciliation_usd {
    group_label: " USD"
    type: number
    value_format_name: decimal_2
    description: "Abs Cost reconciliation calculation, total_cashout_usd - final_withdrawal_amount_usd - fintech_cost_usd."
    sql: abs(${fintech_cost_reconciliation_usd}) ;;
  }

  dimension: pct_fintech_cost_reconciliation_usd {
    group_label: " USD"
    type: number
    value_format_name: percent_2
    description: "${abs_fintech_cost_reconciliation_usd} / ${initial_withdrawal_amount_usd}"
    sql: ${abs_fintech_cost_reconciliation_usd} / ${initial_withdrawal_amount_usd} ;;
  }

  dimension: fx_revenue_usd{
    type: number
    group_label: "Calculated Fields"
    description: "if(is_initial_and_final_currency_the_same = 'No';
                  fintech_revenue_usd - (provider_fixed_revenue_usd + provider_variable_revenue_usd)"
    sql:
      iff(
        ${is_initial_and_final_currency_the_same} = 'No',
        ${fintech_revenue_usd} - (${provider_fixed_revenue_usd} + ${provider_variable_revenue_usd}),
        0);;
  }
#}

#################
#--- MEASURES ---#
#################

#{

  ######################
  #--- Count of IDs ---#
  ######################

  #{
  measure: count_transactions {
    type: count_distinct
    group_label: "Count of IDs"
    sql: ${transaction_id} ;;
  }
  measure: count_fx_transactions {
    type: count_distinct
    group_label: "Count of IDs"
    description: "Count transactions where is_initial_and_final_currency_the_same = no"
    sql: iff(${is_initial_and_final_currency_the_same} = 'No', ${transaction_id}, null) ;;
  }
  measure: total_withdrawal_status_paid {
    type:  count_distinct
    group_label: "Count of IDs"
    label: "Count withdrawals"
    description: "All withdrawals have withdrawal_status = paid"
    value_format_name: decimal_0
    sql: ${transaction_id};;
  }
  measure: total_withdrawal_status_paid_without_tms_transaction {
    type:  count_distinct
    group_label: "Count of IDs"
    label: "Count withdrawals - without tms transaction"
    description: "tms_financial_transaction_id is null"
    value_format_name: decimal_0
    sql: case when ${tms_financial_transaction_id} is null then ${transaction_id} end;;
  }

  #}

  #################
  #--- Sum USD ---#
  #################

  #{
  measure: total_initial_withdrawal_amount_usd {
    type: sum
    group_label: "Sum USD"
    description: "Sum of initial withdrawal amount usd"
    label: "Total initial withdrawal amount usd"
    value_format_name: currency_value_format
    sql: ${initial_withdrawal_amount_usd} ;;
  }
  measure: total_fintech_revenue_usd {
    type: sum
    group_label: "Sum USD"
    description: "Sum of fintech revenue usd"
    label: "Total Fintech Revenue USD"
    value_format_name: currency_value_format
    sql: ${fintech_revenue_usd} ;;
  }
  measure: total_fintech_cost_usd {
    type: sum
    group_label: "Sum USD"
    description: "Sum of fintech cost usd"
    label: "Total Fintech Cost USD"
    value_format_name: currency_value_format
    sql: ${fintech_cost_usd} ;;
  }
  measure: total_fintech_margin_usd {
    type: sum
    group_label: "Sum USD"
    description: "Sum of fintech margin usd"
    label: "Total Fintech Margin USD"
    value_format_name: currency_value_format
    sql: ${fintech_margin_usd} ;;
  }
  measure: total_final_withdrawal_amount_usd {
    type: sum
    group_label: "Sum USD"
    description: "Sum of final_withdrawal_amount_usd"
    value_format_name: currency_value_format
    sql: ${final_withdrawal_amount_usd} ;;
  }
  measure: sum_total_cashout_usd {
    type: sum
    group_label: "Sum USD"
    description: "Sum of total_cashout_usd"
    value_format_name: currency_value_format
    sql: ${total_cashout_usd} ;;
  }
  measure: total_final_cash_gap_reconciliation_usd {
    type: sum
    group_label: "Sum USD"
    description: "Cash reconciliation of Fintech Margin vs. change in Deel balances (Contractor's balance and Deel bank account balance)"
    value_format_name: currency_value_format
    sql: ${final_cash_gap_reconciliation_usd} ;;
  }
  measure: total_fintech_revenue_reconciliation_usd {
    type: sum
    group_label: "Sum USD"
    description: "Revenue reconciliation calculation, initial_withdrawal_amount_usd - final_withdrawal_amount_usd - fintech_revenue_usd."
    value_format_name: currency_value_format
    sql: ${fintech_revenue_reconciliation_usd} ;;
  }
  measure: total_fintech_cost_reconciliation_usd {
    type: sum
    group_label: "Sum USD"
    description: "Cost reconciliation calculation, total_cashout_usd - final_withdrawal_amount_usd - fintech_cost_usd."
    value_format_name: currency_value_format
    sql: ${fintech_cost_reconciliation_usd} ;;
  }
  measure: fintech_margin_usd_per_payment {
    type: number
    group_label: "Sum USD - Per Payment"
    description: "total_fintech_margin_usd /  count_transactions"
    value_format: "$0.00"
    sql: ${total_fintech_margin_usd} /  ${count_transactions};;
  }
  measure: fintech_revenue_usd_per_payment {
    type: number
    group_label: "Sum USD - Per Payment"
    label:: "Fintech Revenue USD per Payment"
    description: "total_fintech_revenue_usd /  count_transactions"
    value_format: "$0.00"
    sql: ${total_fintech_revenue_usd} /  ${count_transactions};;
  }
  measure: fintech_cost_usd_per_payment {
    type: number
    group_label: "Sum USD - Per Payment"
    label:: "Fintech Cost USD per Payment"
    description: "total_fintech_cost_usd /  count_transactions"
    value_format: "$0.00"
    sql: ${total_fintech_cost_usd} /  ${count_transactions};;
  }
  #}

  ########################
  #--- Sum USD - Revenue stream ---#
  ########################

  measure: total_fx_payout_spread_revenue_usd {
    type: sum
    group_label: "Sum USD - Revenue stream"
    description: "Revenue stream id 17 realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)"
    value_format_name: currency_value_format
    sql: ${fx_payout_spread_revenue_usd} ;;
  }

  measure: total_payout_exchange_fixed_revenue_usd {
    type: sum
    group_label: "Sum USD - Revenue stream"
    description: "Revenue stream id 23 realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)"
    value_format_name: currency_value_format
    sql: ${payout_exchange_fixed_revenue_usd} ;;
  }

  measure: total_payout_exchange_variable_revenue_usd {
    type: sum
    group_label: "Sum USD - Revenue stream"
    description: "Revenue stream id 24 realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)"
    value_format_name: currency_value_format
    sql: ${payout_exchange_variable_revenue_usd} ;;
  }

  measure: total_provider_fixed_revenue_usd {
    type: sum
    group_label: "Sum USD - Revenue stream"
    description: "Revenue stream id 25 realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)"
    value_format_name: currency_value_format
    sql: ${provider_fixed_revenue_usd} ;;
  }

  measure: total_provider_variable_revenue_usd {
    type: sum
    group_label: "Sum USD - Revenue stream"
    description: "Revenue stream id 26 realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)"
    value_format_name: currency_value_format
    sql: ${provider_variable_revenue_usd} ;;
  }

  measure: total_transfer_wise_fee_revenue_usd {
    type: sum
    group_label: "Sum USD - Revenue stream"
    description: "Revenue stream id 30 realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)"
    value_format_name: currency_value_format
    sql: ${transfer_wise_fee_revenue_usd} ;;
  }

  measure: total_provider_cross_border_revenue_usd {
    type: sum
    group_label: "Sum USD - Revenue stream"
    description: "Revenue stream id 77 realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)"
    value_format_name: currency_value_format
    sql: ${provider_cross_border_revenue_usd} ;;
  }


  measure: total_deel_card_fee_revenue_usd {
    type: sum
    group_label: "Sum USD - Revenue stream"
    description: "Revenue stream id ('2', '3', '4') realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)"
    value_format_name: currency_value_format
    sql: ${deel_card_fee_revenue_usd} ;;
  }

  measure: total_deel_card_fx_revenue_usd {
    type: sum
    group_label: "Sum USD - Revenue stream"
    description: "Revenue stream id ('13', '14') realized by deel, in USD (converted at the moment the withdrawal is processed by Deel)"
    value_format_name: currency_value_format
    sql: ${deel_card_fx_revenue_usd} ;;
  }

  ########################
  #--- Sum USD - Calculated ---#
  ########################

  measure: total_fx_revenue_usd {
    type: sum
    group_label: "Sum USD - FX"
    label:: "Total FX Revenue USD"
    value_format_name: currency_value_format
    sql: ${fx_revenue_usd};;
  }
  measure: avg_fx_revenue_usd {
    type: number
    group_label: "Sum USD - FX"
    label:: "Avg FX Revenue USD"
    description: "total_fx_revenue_usd / count_transactions"
    value_format: "$0.00"
    sql: ${total_fx_revenue_usd} / ${count_transactions};;
  }
  measure: fx_revenue_per_fx_transaction {
    type: number
    group_label: "Sum USD - FX"
    label:: "FX Revenue USD per FX Transaction "
    description: "total_fx_revenue_usd / count_fx_transactions"
    value_format: "$0.00"
    sql:div0(${total_fx_revenue_usd}, ${count_fx_transactions});;
  }

  ########################
  #--- Revenue to GMV ---#
  ########################
  measure: total_provider_fx_final_withdrawal_amount_usd {
    type: sum
    group_label: "Sum USD - FX"
    description: "iff(${is_provider_running_fx_conversion}='Yes', 0,${final_withdrawal_amount_usd})"
    value_format_name: currency_value_format
    sql: iff(${is_provider_running_fx_conversion}='Yes', 0,${final_withdrawal_amount_usd}) ;;
  }
  measure: total_fx_withdrawal_amount_usd {
    type: sum
    group_label: "Sum USD - FX"
    label: "Total FX Withdrawal Amount USD"
    description: "iff(${has_fx_initial_final_withdrawal_currency}='Yes', 0,${final_withdrawal_amount_usd})"
    value_format_name: currency_value_format
    sql: iff(${is_initial_and_final_currency_the_same}='Yes', 0,${final_withdrawal_amount_usd}) ;;
  }
  measure: total_non_fx_withdrawal_amount_usd {
    type: sum
    group_label: "Sum USD - FX"
    label:: "Total non-FX Withdrawal Amount USD"
    description: "iff(${has_fx_initial_final_withdrawal_currency}='No', 0,${final_withdrawal_amount_usd})"
    value_format_name: currency_value_format
    sql: iff(${is_initial_and_final_currency_the_same}='No', 0,${final_withdrawal_amount_usd}) ;;
  }

  ########################
  #--- Revenue to GMV ---#
  ########################

  #{
  measure: total_gmv_without_revenue_usd {
    type: sum
    group_label: "Revenue to GMV USD"
    label:: "Total GMV without Revenue USD"
    value_format_name: currency_value_format
    sql: iff(${has_fintech_revenue} = 'No', ${final_withdrawal_amount_usd}, 0);;
  }
  measure: pct_gmv_without_revenue_usd {
    type: number
    group_label: "Revenue to GMV USD"
    label:: "Pct GMV without Revenue USD"
    value_format_name: percent_2
    sql: div0(${total_gmv_without_revenue_usd}, ${total_final_withdrawal_amount_usd});;
  }
  measure: total_revenue_to_gmv_in_usd {
    type: number
    group_label: "Revenue to GMV USD"
    label:: "Total Revenue to GMV in USD"
    description: "Amount of revenue in USD per GMV (final_withdrawal_amount)"
    value_format: "$0.00000"
    sql: div0(${total_fintech_revenue_usd}, ${total_final_withdrawal_amount_usd});;
  }
  #}
  ########################
  #--- Sum USD - Costs ---#
  ########################
  #{
  measure: total_tms_provider_fixed_fee_usd {
    type: sum
    group_label: "Sum USD - Costs"
    description: "non-Fx Fee charged by Provider and communicated in TMS, in USD"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${tms_provider_fixed_fee_usd} ;;
  }
  measure: total_tms_provider_tax_fee_usd {
    type: sum
    group_label: "Sum USD - Costs"
    description: "Tax fees charged by provider, in USD (so far, applicable to BRL and COP, for Dlocal)"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${tms_provider_tax_fee_usd} ;;
  }
  measure: total_provider_fx_spread_fee {
    type: sum
    group_label: "Sum USD - Costs"
    description: "Fx Spread Fee charged by provider, in USD (Applied Provider rate vs. Live Provider rate, if available, or vs. Live TMS rate)"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${provider_fx_spread_fee} ;;
  }
  measure: total_provider_fx_fee_diff_live_rate {
    type: sum
    group_label: "Sum USD - Costs"
    description: "Fx Impact caused by difference of live rates, TMS vs. Provider"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${provider_fx_fee_diff_live_rate} ;;
  }
  measure: total_impact_diff_rate_platform_vs_tms {
    type: sum
    group_label: "Sum USD - Costs"
    description: "Sum of impact diff rate platform vs tms"
    label: "Total impact diff rate platform vs tms"
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${impact_diff_rate_platform_vs_tms} ;;
  }
  measure: sum_impact_diff_rate_plataform_plus_provider_fx_fee_diff_live_rate {
    type: sum
    group_label: "Sum USD - Costs"
    description: "${impact_diff_rate_platform_vs_tms} + ${provider_fx_fee_diff_live_rate}"
    value_format_name: decimal_2
    sql: (coalesce(${impact_diff_rate_platform_vs_tms},0) + coalesce(${provider_fx_fee_diff_live_rate},0)) ;;
  }
  #}
  ###################
  #--- Sum Rates ---#
  ###################

  #{
  measure: sum_impact_diff_rate_platform_vs_tms {
    type: sum
    group_label: "Sum Rates"
    value_format_name: decimal_2
    sql: ${impact_diff_rate_platform_vs_tms};;
  }
  measure: sum_payment_platform_conversion_live_rate {
    type: sum
    group_label: "Sum Rates"
    value_format_name: decimal_2
    sql: ${payment_platform_conversion_live_rate};;
  }

  #}

  ##########################
  #--- Percentage - USD ---#
  ##########################

  #{
  measure: fintech_margin_percent {
    type:  number
    group_label: "Percentage - USD"
    description: "total_fintech_margin_usd/total_fintech_revenue_usd"
    label: "Fintech margin percent"
    value_format_name: percent_2
    sql: ${total_fintech_margin_usd}/NULLIF(${total_fintech_revenue_usd},0) ;;
  }
  measure: pct_revenue_to_gmv {
    type: number
    group_label: "Percentage - USD"
    label:: "Pct Revenue to GMV"
    description: "Fintech_revenue_usd / final_withdrawal_amount"
    value_format_name: percent_2
    sql: ${total_revenue_to_gmv_in_usd};;
  }
  #}

  #####################################
  #--- Reconciliation metrics ---#
  #####################################

  #{
  measure: count_fintech_cost_reconciliation_less_than_1 {
    type:  count_distinct
    group_label: "Reconciliation"
    value_format_name: decimal_0
    description: "count_distinct abs(${fintech_cost_reconciliation}) < 1"
    sql: case when abs(${fintech_cost_reconciliation_usd}) < 1 then ${withdrawal_id} end;;
  }
  measure: count_fintech_revenue_reconciliation_less_than_1 {
    type:  count_distinct
    group_label: "Reconciliation"
    description: "count_distinct fintech_revenue_reconciliation = 0"
    value_format_name: decimal_0
    sql: case when abs(${fintech_revenue_reconciliation_usd}) < 1 then ${withdrawal_id} end;;
  }
  measure: pct_fintech_revenue_reconciliation_less_than_1 {
    group_label: "Reconciliation"
    value_format_name: percent_2
    description: "DIV0(${fintech_revenue_reconciliation_zero},${total_withdrawal})"
    sql: DIV0(${count_fintech_revenue_reconciliation_less_than_1},${total_withdrawal_status_paid});;
  }
  measure: pct_fintech_cost_econciliation_less_than_1 {
    group_label: "Reconciliation"
    value_format_name: percent_2
    description: "DIV0(${count_fintech_cost_reconciliation_less_than_1},${total_withdrawal})"
    sql: DIV0(${count_fintech_cost_reconciliation_less_than_1},${total_withdrawal_status_paid});;
  }

  #}

  #####################################
  #--- Percentage - Local Currency ---#
  #####################################

  #{
  measure: percent_without_tms_transaction_total_paid {
    type:  number
    group_label: "Percentage - LC"
    label: "Percent without tms transaction - total paid"
    value_format_name: percent_2
    sql: div0(${total_withdrawal_status_paid_without_tms_transaction},${total_withdrawal_status_paid}) ;;
  }
  measure: percent_total_paid_total_transactions {
    type:  number
    group_label: "Percentage - LC"
    label: "Percent total paid - total transactions"
    value_format_name: percent_2
    sql: div0(${total_withdrawal_status_paid},${count_transactions}) ;;
  }

  #}

  ############################
  #--- Percentage - Rates ---#
  ############################

  #{
  measure: ratio_provider_live_rate__payment_plataform_conversion_live_rate {
    type: number
    group_label: "Percentage - Rates"
    description: "${provider_live_rate} / ${payment_platform_conversion_live_rate} "
    value_format_name: percent_2
    sql: DIV0(${sum_impact_diff_rate_platform_vs_tms}, ${sum_payment_platform_conversion_live_rate}) ;;
  }
  measure: ratio_impact_diff_rate_plataform_plus_provider_fx_fee_diff_live_rate__total_cost_usd {
    type: number
    group_label: "Percentage - Rates"
    description: "${impact_diff_rate_plataform_plus_provider_fx_fee_diff_live_rate} / ${total_fintech_cost_usd}"
    value_format_name: percent_2
    sql: DIV0(${sum_impact_diff_rate_plataform_plus_provider_fx_fee_diff_live_rate}, ${total_fintech_cost_usd}) ;;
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
