include: "/looker/views/dbt_finance/base/deposit_liabilities.view.lkml"

view: +deposit_liabilities {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Henrique AKio' ;;
## Created date:2023/12/26;;
## Updated date:2023/12/26;;
## Description:'';;

#}

##################
#---PARAMETERS---#
##################

#{
#}

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [
      contract_id,
      contract_oid,
      invoice_id,
      transaction_type,
      type
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

#}

##################
#----MEASURES----#
##################

#{
  measure: sum_amount_lc {
    type: sum
    sql: ${TABLE}.invoice_amount;;
    description: "transactional value in local currency"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_amount_usd {
    type: sum
    sql: ${TABLE}.invoice_amount_usd_todays_fx_rate;;
    description: "transactional value in USD calculated with current daily fx rates"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_deposit_amount_lc {
    type: sum
    filters: [transaction_type: "deposit"]
    sql: ${TABLE}.invoice_amount;;
    description: "sum_deposit_amount in contract currency"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_refund_amount_lc {
    type: sum
    filters: [transaction_type: "refund"]
    sql: ${TABLE}.invoice_amount;;
    description: "sum_refund_amount in contract currency"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_deposit_amount_usd {
    type: sum
    filters: [transaction_type: "deposit"]
    sql: ${TABLE}.invoice_amount_usd_todays_fx_rate;;
    description: "sum_deposit_amount converted to USD with daily rates"
    value_format_name: million_thousand_value_format
    drill_fields: [detail*]
  }

  measure: sum_refund_amount_usd {
    type: sum
    filters: [transaction_type: "refund"]
    sql: ${TABLE}.invoice_amount_usd_todays_fx_rate;;
    description: "sum_refund_amount converted to USD with daily rates"
    value_format_name: negative_million_thousand_value_format
    drill_fields: [detail*]
  }

#}

}
