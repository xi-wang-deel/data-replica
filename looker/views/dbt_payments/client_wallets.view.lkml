view: client_wallets {
  sql_table_name:
  -- if dev -- dev_analytics.payments.client_wallets
  -- if prod -- analytics.payments.client_wallets
  ;;

  ##################
  #---VIEW ADMIN---#
  ##################

  ## Owner: Marc Ballbé
  ## Created date: 2024-10-09
  ## Updated date: 2024-10-09
  ## Description: Tracks client wallets at the 'account' granularity. Dimension table


  ##################
  #---DIMENSIONS---#
  ##################

  dimension: provider_wallet_id {
    primary_key: yes
    type: string
    description: "Provider Wallet ID"
    sql: ${TABLE}."PROVIDER_WALLET_ID" ;;
  }

  dimension: legal_entity_id {
    type: number
    description: "Legal Entity's ID"
    sql: ${TABLE}."LEGAL_ENTITY_ID" ;;
  }

  dimension: provider {
    type: string
    description: "Provider of the Wallet"
    sql: ${TABLE}."PROVIDER" ;;
  }

  dimension: status {
    type: string
    description: "Status of the Wallet"
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: has_accepted_tnc {
    label: "Has Accepted T&C"
    type: yesno
    description: "True if client has accepted Wallet's Terms and Conditions"
    sql: ${TABLE}."HAS_ACCEPTED_TNC" ;;
  }

  dimension_group: created {
    type: time
    description: "When the account was created"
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
    type: time
    description: "When Terms and Conditions were accepted"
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
    sql: ${provider_wallet_id}  ;;
    value_format_name: decimal_0
  }

  measure: count_legal_entities {
    type: count_distinct
    description: "Count of distinct Legal Entity ID"
    sql: ${legal_entity_id}  ;;
    value_format_name: decimal_0
  }
}
