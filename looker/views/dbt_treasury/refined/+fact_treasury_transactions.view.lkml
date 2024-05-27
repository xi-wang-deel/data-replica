include: "/looker/views/dbt_treasury/base/fact_treasury_transactions.view.lkml"

view: +fact_treasury_transactions {

##################
#---PARAMETERS---#
##################

#{
  parameter: timeframe_picker {
    label: "Date Aggregation"
    description: "Dynamic time frame to change between date, week, month and quarter"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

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
  dimension: created_dynamic_timeframe {
    type: string
    sql:
      CASE
        WHEN {% parameter timeframe_picker %} = 'Date' THEN ${created_date}
        WHEN {% parameter timeframe_picker %} = 'Week' THEN ${created_week}
        WHEN {% parameter timeframe_picker %} = 'Month' THEN ${created_month}
        WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${created_quarter}
      END ;;
    description: "Dynamic timeframe allowing date agregation in filters - created_at."
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: reconciliations_mismatch {
    type: number
    sql:
        case
            when ${reconciliations.attachment_counter_party_currency} = ${counter_party_currency}
            then
            round(${counter_party_amount} - ${reconciliations.attachment_counter_party_amount},3)
            else 0
            end;;
  }

  dimension: fee_usd {
    type: number
    group_label: " USD"
    sql: ${TABLE}."FEE" * (round(${TABLE}."USD_AMOUNT",2)/nullif(${TABLE}."AMOUNT",0)) ;;
  }

  dimension: notional_pool_direction {
    type: string
    group_label: " Notional pool"
    group_item_label: "Direction"
    description: "hard coded fix for FX cash pooling accounts. These accounts will not show as a outgoing if the transactions is negative, the amount is always net with the main currency account"
    sql: iff(${financial_account_id} = 5547, 'INCOMING',${direction}) ;;
  }

#}

#################
#--- MEASURES ---#
#################

#{

  ###############
  #### Count ####
  ###############

  #{
  measure: count_transactions {
    type: count_distinct
    group_label: "Count"
    description: "Count distinct financial_transaction_id"
    sql: ${financial_transaction_id} ;;
    drill_fields: [detail*]
  }
  measure: count_reconciled_transactions {
    type: count_distinct
    group_label: "Count"
    label: "Count Reconciled Transactions"
    description: "Count of reconciled transactions (is_reconciled_within_window = true)"
    sql: iff(${reconciliations.is_reconciled} = true, ${financial_transaction_id}, null) ;;
    drill_fields: [detail*]
  }
  measure: count_unreconciled_transactions {
    type: count_distinct
    group_label: "Count"
    label: "Count Unreconciled Transactions"
    description: "Count of unreconciled transactions (is_reconciled_within_window = false)"
    sql: iff(${reconciliations.is_reconciled} = false or ${reconciliations.is_reconciled} is null, ${financial_transaction_id}, null) ;;
    drill_fields: [detail*]
  }
  measure: count_reconciled_transactions_window {
    type: count_distinct
    group_label: "Count"
    label: "Count Reconciled Transactions (Window)"
    description: "Count of reconciled transactions (is_reconciled_within_window = true)"
    sql: iff(${is_reconciled_within_window} = true, ${financial_transaction_id}, null) ;;
    drill_fields: [detail*]
  }
  measure: count_unreconciled_transactions_window {
    type: count_distinct
    group_label: "Count"
    label: "Count Unreconciled Transactions (Window)"
    description: "Count of unreconciled transactions (is_reconciled_within_window = false)"
    sql: iff(${is_reconciled_within_window} = false or ${is_reconciled_within_window} is null, ${financial_transaction_id}, null) ;;
    drill_fields: [detail*]
  }

  #}

  ############
  #### LC ####
  ############

  #{
  measure: sum_amount {
    type: sum
    group_label: " LC"
    label: "Sum Abs Amount"
    description: "Sum of amounts, without differentiating whether the transaction is incoming or outgoing"
    value_format_name: million_thousand_value_format
    sql: ${TABLE}."AMOUNT" ;;
  }
  measure: sum_net_amount {
    type: sum
    group_label: " LC"
    label: "Sum Net Amount"
    description: "Sum of amounts, differentiating (outgoing negative) whether the transaction is incoming or outgoing"
    value_format_name: million_thousand_value_format
    sql: iff(${direction} = 'INCOMING', ${amount}, ${amount} * -1) ;;
  }
  measure: sum_fee {
    type: sum
    group_label: " LC"
    description: "Sum of fees"
    value_format_name: million_thousand_value_format
    sql: ${TABLE}."FEE" ;;
  }
  measure: sum_tax_fee {
    type: sum
    group_label: " LC"
    description: "Sum of tax fee"
    value_format_name: million_thousand_value_format
    sql: ${TABLE}."TAX_FEE" ;;
  }
  #}

  #############
  #### USD ####
  #############

  #{
  measure: sum_amount_usd {
    type: sum
    group_label: " USD"
    label: "Sum Abs Amount USD"
    description: "Sum of amounts USD, without differentiating whether the transaction is incoming or outgoing"
    value_format_name: currency_value_format
    sql: ${TABLE}."USD_AMOUNT" ;;
  }
  measure: sum_net_amount_usd {
    type: sum
    group_label: " USD"
    description: "Sum of amounts USD, differentiating (outgoing negative) whether the transaction is incoming or outgoing"
    label: "Sum Net Amount Usd"
    value_format_name: currency_value_format
    sql: iff(${direction} = 'INCOMING', ${usd_amount}, ${usd_amount} * -1) ;;
  }
  measure: sum_fee_usd {
    type: sum
    group_label: " USD"
    description: "Sum of fee_usd"
    value_format_name: currency_value_format
    sql: ${TABLE}."FEE" * (round(${TABLE}."USD_AMOUNT",2)/nullif(${TABLE}."AMOUNT",0)) ;;
  }

  #}


  ############
  #### FX ####
  ############

  #{
  measure: sum_provider_fx_rate {
    type: sum
    group_label: " FX"
    value_format_name: million_thousand_value_format
    sql: ${TABLE}."PROVIDER_FX_RATE" ;;
  }
  #}

  ####################
  #### Percentage ####
  ####################

  #{
  measure: percentage_reconciled_transactions {
    type: number
    group_label: "Percentage"
    label: "Percentage Reconciled Transactions"
    value_format_name: percent_2
    description: "Percentage of reconciled transactions (count_reconciled_transactions_window / Total)"
    sql: DIV0(${count_reconciled_transactions},${count_transactions}) ;;
    drill_fields: [detail*]
  }
  measure: percentage_unreconciled_transactions {
    type: number
    group_label: "Percentage"
    label: "Percentage unreconciled Transactions"
    value_format_name: percent_2
    description: "Percentage of unreconciled transactions (count_unreconciled_transactions_window / Total)"
    sql: DIV0(${count_unreconciled_transactions},${count_transactions}) ;;
    drill_fields: [detail*]
  }

  measure: percentage_reconciled_transactions_window {
    type: number
    group_label: "Percentage"
    label: "Percentage Reconciled Transactions (Window)"
    value_format_name: percent_2
    description: "Percentage of reconciled transactions (count_reconciled_transactions_window / Total)"
    sql: DIV0(${count_reconciled_transactions_window},${count_transactions}) ;;
    drill_fields: [detail*]
  }
  measure: percentage_unreconciled_transactions_window {
    type: number
    group_label: "Percentage"
    label: "Percentage unreconciled Transactions (Window)"
    value_format_name: percent_2
    description: "Percentage of unreconciled transactions (count_unreconciled_transactions_window / Total)"
    sql: DIV0(${count_unreconciled_transactions_window},${count_transactions}) ;;
    drill_fields: [detail*]
  }
  #}

  ################
  #### Others ####
  ################

  #{
  measure: mismatches_sum {
    type: sum
    precision: 2
    sql: ${reconciliations_mismatch} ;;
    drill_fields: [detail*]
  }
  #}



#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{

#}

}
