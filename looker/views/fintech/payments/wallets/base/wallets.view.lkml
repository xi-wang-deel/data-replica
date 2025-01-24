view: wallets {
  sql_table_name:
  -- if dev -- dev_analytics.payments.wallets
  -- if prod -- analytics.payments.wallets
  ;;

  ##################
  #---VIEW ADMIN---#
  ##################

  ## Owner: Marc Ballbé
  ## Created date: 2024-10-09
  ## Updated date: 2024-10-09
  ## Description: One row of data illustrates "account" like data. Account id, provider and so on. This can be connected to wallet transactions for more data on individual transactions
  
  ############
  #---SETS---#
  ############
  
  set: detail {
    fields: [
      profile_id,
      account_id,
      status,
      status_reason,
      has_accepted_tnc
    ]
  }

  ##################
  #---DIMENSIONS---#
  ##################

  dimension: wallet_id {
    primary_key: yes
    type: string
    description: "Wallet ID"
    sql: ${TABLE}."WALLET_ID" ;;
  }

  dimension: profile_id {
    type: number
    description: "Contractor's Profile ID"
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: account_id {
    type: number
    description: "Contractor's Account ID"
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: status {
    type: string
    description: "Status of the Wallet.
    NEW: Wallet has not been requested, most likely due to missing data/documents.
    PENDING: Wallet has been requested and is being reviewed by Alviere.
    ACTION_REQUIRED: Wallet has been reviewed and needs to be updated.
    READY: Wallet has been approved, but is not being used yet.
    ACTIVE: Wallet has been approved and is being used.
    CLOSED (soon to be INACTIVE): Wallet has been deactivated."
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: status_reason {
    type: string
    description: "Reason for the status of account if in error state; stage validation, invalid business information, business name mismatch"
    sql: ${TABLE}."STATUS_REASON" ;;
  }

  dimension: status_error_description {
    type: string
    description: "Description of the error provided by Alviere. Null if no error"
    sql: ${TABLE}."STATUS_ERROR_DESCRIPTION" ;;
  }

  dimension: status_error_description_details {
    type: string
    description: "Additional details on the error provided by Alviere. Null if no error"
    sql: ${TABLE}."STATUS_ERROR_DESCRIPTION_DETAILS" ;;
  }

  dimension: provider {
    type: string
    description: "Provider of the Wallet"
    sql: ${TABLE}."PROVIDER" ;;
  }

  dimension: has_accepted_tnc {
    label: "Has Accepted T&C"
    type: yesno
    description: "True if user has accepted Wallet's Terms and Conditions"
    sql: ${TABLE}."HAS_ACCEPTED_TNC" ;;
  }

  dimension_group: created {
    type: time
    description: "Time when the wallet was created"
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension_group: tnc_accepted {
    label: "T&C Accepted"
    description: "Time when the Terms and Contitions were accepted"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."TNC_ACCEPTED_AT" ;;
  }

  ##################
  #--- MEASURES ---#
  ##################


  measure: count_wallets {
    type: count_distinct
    description: "Count of distinct Wallet ID"
    sql: ${wallet_id}  ;;
    value_format_name: decimal_0
    drill_fields: [detail*]
  }

  measure: count_users {
    type: count_distinct
    description: "Count of distinct Profile ID"
    sql: ${profile_id}  ;;
    value_format_name: decimal_0
    drill_fields: [detail*]
  }
}
