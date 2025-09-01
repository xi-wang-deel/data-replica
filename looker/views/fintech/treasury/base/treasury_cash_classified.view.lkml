view: treasury_cash_classified {
  sql_table_name:
   -- if dev -- dev_analytics.treasury.treasury_cash_classified
   -- if prod -- analytics.treasury.treasury_cash_classified
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:12/05/24;;
## Updated date:12/05/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    group_label: " IDs"
    sql: ${TABLE}.unique_key ;;
    description: "Unique primary surrogate key (financial_transaction_id, invoice_type, contract_type)"
  }

  dimension: financial_transaction_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.financial_transaction_id ;;
    description: "id for financial transaction"
  }

  dimension: reconciliation_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.reconciliation_id ;;
    description: "reconciliation id"
  }

  dimension: financial_account_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.financial_account_id ;;
    description: "Financial Account ID"
  }

  dimension: direction {
    type: string
    sql: ${TABLE}.direction ;;
    description: "Direction of transaction"
  }

  dimension: invoice_payment_method {
    type: string
    sql: ${TABLE}.invoice_payment_method ;;
    description: "Payment method from the invoice"
  }

  dimension: deel_platform_type {
    type: string
    sql: ${TABLE}.deel_platform_type ;;
    description: "Deel Platform type"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "currency of transaction"
  }

  dimension: provider {
    type: string
    sql: ${TABLE}.provider ;;
    description: "financial provider"
  }

  dimension: invoice_type {
    type: string
    sql: ${TABLE}.invoice_type ;;
    description: "For each invoice, classify if it's invoice or deposit. Also, which is the invoice contract type"
  }

  dimension: full_cash_category {
    type: string
    sql: ${TABLE}.full_cash_category ;;
    description: "String categorizing the Cash Category | L1 | L2 "
  }

  dimension: cash_category_l1 {
    type: string
    sql: ${TABLE}.cash_category_l1 ;;
    description: "Shows the L1 category for each financial transaction (intercompany, funding, financial..)"
  }

  dimension: cash_category_l2 {
    type: string
    sql: ${TABLE}.cash_category_l2 ;;
    description: "Shows the L2 category for each financial transaction (intercompany, invoice, withdrawal)"
  }

  dimension: cash_category_l3 {
    type: string
    sql: ${TABLE}.cash_category_l3 ;;
    description: "Shows the L3 category for each financial transaction, adds the contract type to the cash_category_l2"
  }

  dimension: fx_forecast_allocation {
    type: string
    sql: ${TABLE}.fx_forecast_allocation ;;
    description: "Show the FX forecast allocation for each financial transaction"
  }

  dimension: cash_category_method {
    type: string
    sql: ${TABLE}.cash_category_method ;;
    description: "Shows how the field source that classified each financial transaction (reconciliation_tags, financial_account, deel_platform_type)"
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}.contract_type ;;
    description: "Type of contract (payg tasks, time based, etc.)"
  }

  dimension: amount_usd {
    type: number
    value_format_name: usd
    sql: ${TABLE}.amount_usd ;;
    description: "Invoice amount in USD"
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "created at date for transaction"
  }

#}

}
