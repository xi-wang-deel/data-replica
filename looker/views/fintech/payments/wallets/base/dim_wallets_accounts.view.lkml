view: dim_wallets_accounts {
  sql_table_name:
  -- if dev -- dev_analytics.payments.dim_wallets_accounts
  -- if prod -- analytics.payments.dim_wallets_accounts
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


  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    description: "Timestamp when the account was first created."
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: external_id {
    type: string
    description: "Legal Entity Id or Platform Id for the user"
    sql: ${TABLE}."EXTERNAL_ID" ;;
  }

  dimension: external_id_type {
    type: string
    description: "Type of external id"
    sql: ${TABLE}."EXTERNAL_ID_TYPE" ;;
  }

  dimension: external_public_id {
    type: string
    description: "External public id for the account."
    sql: ${TABLE}."EXTERNAL_PUBLIC_ID" ;;
  }

  dimension: kyc_level {
    type: string
    description: "The current Know Your Customer (KYC) verification tier or level achieved by the account."
    sql: ${TABLE}."KYC_LEVEL" ;;
  }

  dimension: kyc_status {
    type: string
    description: "The current status of the Know Your Customer (KYC) verification process"
    sql: ${TABLE}."KYC_STATUS" ;;
  }

  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    description: "The UTC timestamp when Fivetran last successfully synced the row."
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: wallet_account_id {
    type: string
    description: "The primary unique identifier for the account record."
    sql: ${TABLE}."WALLET_ACCOUNT_ID" ;;
  }

  ##################
  #--- MEASURES ---#
  ##################

  measure: count {
    type: count
    description: "The total count of records."
  }
}
