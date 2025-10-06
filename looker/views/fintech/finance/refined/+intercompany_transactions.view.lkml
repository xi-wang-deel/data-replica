include: "../base/intercompany_transactions.view.lkml"

view: +intercompany_transactions {


##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2023-12-26
## Updated date: 2023-12-26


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
        buyer_reconciliation_id,
        receiver_reconciliation_id,
        buyer_tms_transaction_id,
        receiver_tms_transaction_id,
        buyer_financial_account_id,
        receiver_financial_account_id,

        buyer_account_name,
        buyer_currency_type,
        buyer_provider,
        buyer_legal_entity_id,
        receiver_provider,
        receiver_legal_entity_id,
        buyer_currency,
        receiver_currency,

        buyer_amount,
        buyer_amount_usd,
        receiver_amount,
        receiver_amount_usd,
        buyer_fixed_fee_lc,
        buyer_fixed_fee_usd,
        receiver_fixed_fee_lc,
        receiver_fixed_fee_usd,
        tms_live_rate_buyer_currency_usd,
        tms_live_rate_receiver_currency_usd,
        tms_live_rate_buyer_receiver,
        conversion_fx_impact_receiver_lc,
        conversion_fx_impact_receiver_usd,
        recalculated_provider_fx_rate,
        total_costs_usd,
        unrec_amount_usd,

        is_wise,
        is_currency_buyer_receiver_the_same,
        is_buyer_multi_transaction,
        is_receiver_multi_transaction,
        is_buyer_multi_currency_transaction,
        is_receiver_multi_currency_transaction,
        is_buyer_multi_account,
        is_receiver_multi_account,
        is_buyer_multi_entity,
        is_receiver_multi_entity,

        buyer_created_date,
        receiver_created_date,

        buyer_tms_transaction_id_array,
        receiver_tms_transaction_id_array,
        buyer_currency_array,
        receiver_currency_array,
        buyer_account_name_array,
        receiver_account_name_array,
        buyer_provider_array,
        receiver_provider_array,
        buyer_legal_entity_id_array,
        receiver_legal_entity_id_array,
        buyer_financial_account_id_array,
        receiver_financial_account_id_array
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: days_buyer_receiver {
    description: " Abs difference in days between buyer_created_date and receiver_created_date"
    sql: abs(diff_days(${intercompany_transactions.buyer_created_date}, ${intercompany_transactions.receiver_created_date})) ;;
    value_format_name: decimal_0
  }
#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_distinct {
    type: count_distinct
    description: "Count of unique key"
    sql: ${unique_key} ;;
    value_format_name: decimal_0
    drill_fields: [detail*]
  }

  measure: sum_buyer_fixed_fee_usd {
    type: sum
    group_label: "Buyer"
    description: "collection of all buyer fixed fees costs in USD, aggregated as a sum"
    sql: ${buyer_fixed_fee_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
  }

  measure: sum_buyer_amount_usd {
    type: sum
    group_label: "Buyer"
    description: "Buyer amount in USD"
    sql: ${buyer_amount_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
  }

  measure: sum_receiver_amount_usd {
    type: sum
    group_label: "Receiver"
    description: "recevier amount in USD"
    sql: ${receiver_amount_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
  }

  measure: sum_receiver_fixed_fee_usd {
    type: sum
    group_label: "Receiver"
    description: "collection of all receiver fixed fees costs in USD, aggregated as a sum"
    sql: ${receiver_fixed_fee_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
  }

  measure: sum_total_cost_usd {
    type: sum
    description: "aggregated sum of all costs included in transactions in USD"
    sql: ${total_costs_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
  }

  measure: sum_unreconciled_amount_usd {
    type: sum
    description: "aggregated sum of all unreconciled amounts in USD"
    sql: ${unrec_amount_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
  }

  measure: sum_conversion_fx_impact_receiver_usd {
    type: sum
    group_label: "Receiver"
    description: "aggreagated fx conversion impact cost in USD"
    sql: ${conversion_fx_impact_receiver_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
