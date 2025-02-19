view: fintech__margin_payin_attributes {
  sql_table_name:
   -- if dev -- dev_analytics.finance.fintech__margin_payin_attributes
   -- if prod -- analytics.finance.fintech__margin_payin_attributes
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:02/19/25;;
## Updated date:02/19/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: invoice_id {
    type: string
    hidden: yes
    primary_key: yes
    sql: ${TABLE}.invoice_id ;;
    description: "Unique identifier of each invoice"
  }

  dimension: card_type {
    type: string
    sql: ${TABLE}.card_type ;;
    description: "Type of card, for card transactions"
  }

  dimension: provider_fee_lc {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.provider_fee_lc ;;
    description: "Provider fee in LC, for card transactions"
  }

  dimension: provider_fee_usd {
    type: number
    group_label: " USD"
    value_format_name: decimal_2
    sql: ${TABLE}.provider_fee_usd ;;
    description: "Provider fee in USD, for card transactions"
  }

  dimension: issuing_bank_fee_lc {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.issuing_bank_fee_lc ;;
    description: "Issuing bank fee in LC, for card transactions"
  }

  dimension: issuing_bank_fee_usd {
    type: number
    group_label: " USD"
    value_format_name: decimal_2
    sql: ${TABLE}.issuing_bank_fee_usd ;;
    description: "Issuing bank fee in USD, for card transactions"
  }

  dimension: scheme_card_fee_lc {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    sql: ${TABLE}.scheme_card_fee_lc ;;
    description: "Scheme Card fee in LC, for card transactions"
  }

  dimension: scheme_card_fee_usd {
    type: number
    group_label: " USD"
    value_format_name: decimal_2
    sql: ${TABLE}.scheme_card_fee_usd ;;
    description: "Scheme Card fee in USD, for card transactions"
  }

#}

}
