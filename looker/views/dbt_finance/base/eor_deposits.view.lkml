view: eor_deposits {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_finance.eor_deposits
    -- if prod -- analytics.dbt_finance.eor_deposits
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Updated date: 26/12/23;;
## Description:
# ;;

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

##################
#---DIMENSIONS---#
##################

#{
  dimension: amount {
    type: number
    description: "Deposit/Refund Amount in local currency"
    sql: ${TABLE}."AMOUNT" ;;
  }
  dimension: amount_usd {
    type: number
    description: "Deposit/Refund Amount in local currency"
    sql: ${TABLE}."AMOUNT_USD" ;;
  }
  dimension: category {
    type: string
    description: "Categories: deposit or refund"
    sql: ${TABLE}."CATEGORY" ;;
  }
  dimension: contract_id {
    type: number
    group_label: "IDs"
    description: "Technical ID representing contract ID (numerical value) from fact_contracts table"
    sql: ${TABLE}."CONTRACT_ID" ;;
  }
  dimension: currency {
    type: string
    description: "Contract currency. Currency in which employee or contractor gets paid."
    sql: ${TABLE}."CURRENCY" ;;
  }
  dimension: deposit_name {
    type: string
    description: "accrual_deposit, standard_deposits, accrual_and_severance_deposit_refunds, shield_deposits, shield_deposit_refunds, standard_deposit_refunds, severance_deposits, expected_standard_deposits"
    sql: ${TABLE}."DEPOSIT_NAME" ;;
  }
  dimension: deposit_type {
    type: string
    description: "Shield or eor"
    sql: ${TABLE}."DEPOSIT_TYPE" ;;
  }
  dimension: invoice_id {
    type: number
    group_label: "IDs"
    description: "Technical ID representing invoice ID (numerical value) from fact_invoices table"
    sql: ${TABLE}."INVOICE_ID" ;;
  }
  dimension: is_paired_tms_transaction {
    type: yesno
    description: "Boolean to check if the payment could be paired with 1 or many TMS transactions"
    sql: ${TABLE}."IS_PAIRED_TMS_TRANSACTION" ;;
  }
  dimension_group: issued {
    type: time
    description: "Invoice Issued at date"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."ISSUED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: paid {
    type: time
    description: "Invoice paid at date"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."PAID_AT" ;;
  }
  dimension: parent_invoice_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}."PARENT_INVOICE_ID" ;;
  }
  dimension: transaction_id {
    type: number
    group_label: "IDs"
    description: "Technical ID representing transaction ID (numerical value) from fact_transactions table"
    sql: ${TABLE}."TRANSACTION_ID" ;;
  }
#}

#################
#--- MEASURES ---#
#################

#{
  measure: count {
    type: count
    drill_fields: [detail*]
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################
#{
#}

}
