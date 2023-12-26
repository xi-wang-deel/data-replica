include: "/looker/views/dbt_finance/base/eor_deposits.view.lkml"
view: +eor_deposits {


##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2023-11-28
## Updated date: 2023-12-26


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
#}

############
#---SETS---#
############

#{
  set: detail {
    fields: [
      amount,
      amount_usd,
      category,
      contract_id,
      currency,
      deposit_name,
      deposit_type,
      invoice_id,
      is_paired_tms_transaction,
      issued_date,
      paid_date,
      transaction_id
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: dynamic_timeframe_issued {
    group_label: "Dynamic timeframes"
    type: string
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' then ${issued_date}
        when {% parameter timeframe_picker %} = 'Week' then ${issued_week}
        when {% parameter timeframe_picker %} = 'Month' then ${issued_month}
        when {% parameter timeframe_picker %} = 'Quarter' then ${issued_quarter}
      end ;;
    description: "Invoice Issued at date"
  }
  dimension: dynamic_timeframe_paid {
    group_label: "Dynamic timeframes"
    type: string
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' then ${paid_date}
        when {% parameter timeframe_picker %} = 'Week' then ${paid_week}
        when {% parameter timeframe_picker %} = 'Month' then ${paid_month}
        when {% parameter timeframe_picker %} = 'Quarter' then ${paid_quarter}
      end ;;
    description: "Invoice paid at date"
  }
#}

#################
#--- MEASURES ---#
#################

#{
  measure: sum_amount {
    type: sum
    description: "sum of amount local currency"
    sql: ${amount} ;;
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }
  measure: sum_amount_usd {
    type: sum
    description: "sum of amount_usd"
    sql: ${amount_usd} ;;
    value_format_name: currency_value_format
    drill_fields: [detail*]
  }
  measure: count_invoices {
    type: count_distinct
    group_label: "Count of IDs"
    description: "sum of invoice_id"
    sql: ${invoice_id} ;;
    drill_fields: [detail*]
  }
  measure: count_transactions {
    type: count_distinct
    group_label: "Count of IDs"
    description: "sum of transaction_id"
    sql: ${transaction_id} ;;
    drill_fields: [detail*]
  }
  measure: count_contracts {
    type: count_distinct
    group_label: "Count of IDs"
    description: "sum of contract_id"
    sql: ${contract_id} ;;
    drill_fields: [detail*]
  }
  measure: sum_deposits_usd {
    type: sum
    filters: [category: "deposit"]
    description: ""
    sql: ${amount_usd} ;;
    drill_fields: [detail*]
  }
  measure: sum_refund_usd {
    type: sum
    filters: [category: "refund"]
    description: ""
    sql: ${amount_usd} ;;
    drill_fields: [detail*]
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
