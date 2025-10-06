view: dim_wallets_provider_accounts {
  sql_table_name:
  -- if dev -- dev_analytics.payments.dim_wallets_provider_accounts
  -- if prod -- analytics.payments.dim_wallets_provider_accounts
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
  ##################;;

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    description: "Date account provider record was created."
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: currency {
    type: string
    description: "The currency of the account (e.g., USD, EUR)."
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: provider {
    type: string
    description: "Name of the provider, from list of constants"
    sql: ${TABLE}."PROVIDER" ;;
  }

  dimension: provider_beneficiary {
    type: string
    description: "Provider beneficiary data in a json format"
    sql: ${TABLE}."PROVIDER_BENEFICIARY" ;;
  }

  dimension: provider_reference {
    type: string
    description: "Provider reference for communication with banks, wallet provider, etc"
    sql: ${TABLE}."PROVIDER_REFERENCE" ;;
  }

  dimension: status {
    type: string
    description: "State of the provider account, if it is active or not"
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: storage_type {
    type: string
    description: "Type of storage for the funds in the provider (provider dependant)."
    sql: ${TABLE}."STORAGE_TYPE" ;;
  }

  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    description: "The date and time the account provider record was last modified."
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: wallet_id {
    type: string
    description: "The unique ID of the wallet."
    sql: ${TABLE}."WALLET_ID" ;;
  }

  dimension: wallet_provider_account_id {
    type: string
    description: "The primary unique ID for this account provider record."
    sql: ${TABLE}."WALLET_PROVIDER_ACCOUNT_ID" ;;
  }

  ##################
  #--- MEASURES ---#
  ##################

  measure: count {
    type: count
    description: "The total number of account provider records."
  }
}
