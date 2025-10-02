view: dim_wallets {
  sql_table_name:
  -- if dev -- dev_analytics.payments.dim_wallets
  -- if prod -- analytics.payments.dim_wallets
  ;;

  ##################
  #---VIEW ADMIN---#
  ##################

  ## Owner: Juan Montenegro
  ## Created date: 2025-09-30
  ## Updated date: 2025-09-30
  ## Description:

  ############
  #---SETS---#
  ############


  ##################
  #---DIMENSIONS---#
  ##################

  dimension: account_id {
    type: string
    description: "The unique identifier for the account."
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: available_balance {
    type: number
    description: "The amount of funds available in the balance."
    sql: ${TABLE}."AVAILABLE_BALANCE" ;;
  }

  dimension: balance_enabled {
    type: yesno
    description: "Allow to enable balance calculations only on selected wallets"
    sql: ${TABLE}."BALANCE_ENABLED" ;;
  }

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    description: "Timestamp when the wallet was originally created."
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: currency {
    type: string
    label: "Wallet Currency"
    description: "Currency of the wallet (e.g., USD, EUR)."
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: provider_account_id {
    type: string
    description: "The account identifier used by the external financial service provider."
    sql: ${TABLE}."PROVIDER_ACCOUNT_ID" ;;
  }

  dimension: provider_account_id_old {
    type: string
    description: "The previous account identifier from old schema, if applicable."
    sql: ${TABLE}."PROVIDER_ACCOUNT_ID_OLD" ;;
  }

  dimension: purpose {
    type: string
    description: "Intended use of the wallet"
    sql: ${TABLE}."PURPOSE" ;;
  }

  dimension: issuer_entity {
    type: string
    description: "Issuer entity for the wallet"
    sql: ${TABLE}."ISSUER_ENTITY" ;;
  }

  dimension: total_balance {
    type: number
    description: "Total funds in the wallet."
    sql: ${TABLE}."TOTAL_BALANCE" ;;
  }

  dimension: wallet_id {
    type: string
    description: "The unique identifier for the wallet."
    sql: ${TABLE}."WALLET_ID" ;;
  }

  ##################
  #--- MEASURES ---#
  ##################

  measure: count {
    type: count
    description: "The total number of wallets."
  }

}
