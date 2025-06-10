view: contractor_balances {
  sql_table_name:
    -- if dev -- dev_analytics.finance.contractor_balances
    -- if prod -- analytics.finance.contractor_balances
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Henrique Akio' ;;
## Created date: 2023/12/26;;
## Updated date: 2024/06/27;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{
  set: details {
    fields: [
      profile_id,
      transaction_id,
      transaction_type,
      transaction_currency,
      amount_local_currency,
      amount_usd,
      cumulative_sum_amount_local_currency,
      cumulative_sum_amount_usd,
      negative_local_currency_balance_occurrence_counter,
      is_current_balance,
      is_contractor_blocked,
      created_time
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{


  dimension: admin_link_to_profile {
    type: string
    sql: ${TABLE}."ADMIN_LINK_TO_PROFILE" ;;
    description: "Admin url link to contractor profile"
    link: {
      label: "Admin link to profile"
      url: "{{ admin_link_to_profile }}"
    }
  }

  dimension: amount_local_currency {
    type: number
    value_format_name: decimal_2
    group_label: " Local Currency"
    description: "Transaction amount in local currency"
    sql: ${TABLE}."AMOUNT_LOCAL_CURRENCY" ;;
  }

  dimension: amount_usd {
    type: number
    group_label: " USD"
    description: "Transaction amount in USD"
    sql: ${TABLE}."AMOUNT_USD" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  dimension: blocked_for_days {
    type: number
    description: "How many days since the contractor profile has been blocked"
    sql: ${TABLE}."BLOCKED_FOR_DAYS" ;;
  }

  dimension_group: created {
    type: time
    description: "Timestamp when the transaction was created"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension_group: paid {
    type: time
    description: "Timestamp of contractors balance money movement.
                  Pay-in: transaction created_at
                  Pay-out withdrawal: Withdrawal paid_at."
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.paid_at ;;
  }

  dimension_group: accounting_transaction {
    type: time
    description: "Timestamp of the accounting transaction.
                  For 'pay_out withdrawal' and 'payin_funding_transaction',
                  this is the TMS date; for all other cases, it is the paid date."
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.accounting_transaction_at ;;
  }

  dimension_group: profile_blocked {
    type: time
    description: "Timestamp when the contractor profile was blocked"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."PROFILE_BLOCKED_AT" ;;
  }

  dimension: cumulative_sum_amount_local_currency {
    type: number
    group_label: " Local Currency"
    value_format_name: decimal_2
    description: "Cumulative sum of the balance of a contractor profile for a specific currency"
    sql: ${TABLE}."CUMULATIVE_SUM_AMOUNT_LOCAL_CURRENCY" ;;
  }

  dimension: cumulative_sum_amount_usd {
    type: number
    group_label: " USD"
    description: "Cumulative sum of USD converted transactions of a contractor profile for a specific currency"
    sql: ${TABLE}."CUMULATIVE_SUM_AMOUNT_USD" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  dimension: currently_active_contract_oids {
    type: string
    description: "List of contract oids pertaining to currently active contracts connected to the contractor"
    sql: ${TABLE}."CURRENTLY_ACTIVE_CONTRACT_OIDS" ;;
  }

  dimension: email {
    type: string
    description: "Contractor email"
    sql: ${TABLE}."EMAIL" ;;
  }

  dimension: is_contractor_blocked {
    type: yesno
    group_label: " Booleans"
    description: "Blocked contractors can't access their accounts, sign contracts, add withdrawal methods etc., and they can't withdraw their funds"
    sql: ${TABLE}."IS_CONTRACTOR_BLOCKED" ;;
  }

  dimension: is_current_balance {
    type: yesno
    group_label: " Booleans"
    description: "Boolean flag that is true if it's the latest cumulative sum of the balance of the contractor for a particular local currency"
    sql: ${TABLE}."IS_CURRENT_BALANCE" ;;
  }

  dimension: is_deel_internal {
    type: yesno
    group_label: " Booleans"
    sql: ${TABLE}.is_deel_internal ;;
    description: "Boolean to flag if contractor_profile_id is internal [organization_name = 'Deel HQ']          "
  }

  dimension: has_currently_active_contract {
    type: yesno
    group_label: " Booleans"
    description: "Whether or not the contractor profile currently has an active contract"
    sql: ${TABLE}."HAS_CURRENTLY_ACTIVE_CONTRACT" ;;
  }

  dimension: is_paired_margin_model {
    type: yesno
    group_label: " Booleans"
    description: "boolean to check if transaction is paired with margin model"
    sql: ${TABLE}.is_paired_margin_model ;;
  }

  dimension: is_deel_shield {
    type: yesno
    group_label: " Booleans"
    description: "boolean to check if transaction is deel shield (invoice payment_method = 'internal')"
    sql: ${TABLE}.is_deel_shield ;;
  }

  dimension: is_early_payout_revenue {
    type: yesno
    group_label: " Booleans"
    description: "boolean to check if transaction is early payout revenue from fact_revenues"
    sql: ${TABLE}.is_early_payout_revenue ;;
  }

  dimension: is_funding_transaction {
    type: yesno
    group_label: " Booleans"
    description: "boolean to check if contractor balance transaction is funding transaction"
    sql: ${TABLE}.is_funding_transaction ;;
  }

  dimension: is_deel_advance {
    type: yesno
    group_label: " Booleans"
    description: "boolean to check if transaction is deel_advance (pay-in or pay-out) "
    sql: ${TABLE}.is_deel_advance ;;
  }

  dimension: is_paired_transaction {
    type: yesno
    group_label: " Booleans"
    description: "boolean to check if transaction is_deel_shield or is_early_payout_revenue or is_funding_transaction or is_deel_advance or is_paired_margin_model"
    sql: ${TABLE}.is_paired_transaction ;;
  }

  dimension: is_amount_consistent {
    type: yesno
    group_label: " Booleans"
    description: "boolean to check if amount is consistent. For payout it compares with initial withdrawal amount from contractor_withdrawals_fintech_margin and for pay_in with invoice amount"
    sql: ${TABLE}.is_amount_consistent ;;
  }

  dimension: negative_local_currency_balance_occurrence_counter {
    type: number
    description: "Counter of the occurrences of a negative balance within a local currency so far"
    sql: ${TABLE}."NEGATIVE_LOCAL_CURRENCY_BALANCE_OCCURRENCE_COUNTER" ;;
  }

  dimension: consecutively_negative_balance_in_days {
    type: number
    description: "Number of consecutive days for which the local currency balance was uninterruptedly negative"
    sql: ${TABLE}."CONSECUTIVELY_NEGATIVE_BALANCE_IN_DAYS" ;;
  }

  dimension: profile_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: transaction_currency {
    type: string
    description: "Currency of the transaction"
    sql: ${TABLE}."TRANSACTION_CURRENCY" ;;
  }

  dimension: transaction_id {
    primary_key: yes
    type: number
    group_label: " IDs"
    description: "tms id for in account"
    sql: ${TABLE}."TRANSACTION_ID" ;;
  }

  dimension: contract_id {
    type: number
    group_label: " IDs"
    description: "Contract ID associated to the Transaction"
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: transaction_type {
    type: string
    description: "Type of the transaction, either pay-in or pay-out"
    sql: ${TABLE}."TRANSACTION_TYPE" ;;
  }

  dimension: transaction_subtype {
    type: string
    description:
    "Add more granularity for the transaction type.
      Pay-out: withdrawal or deel advance
      Pay-in: invoice, deel advance or deel cards"
    sql: ${TABLE}.transaction_subtype ;;
  }

  dimension: contract_contractor_type {
    type: string
    description: "Identifies if the contract has both profile and contract as IC"
    sql: ${TABLE}.contract_contractor_type ;;
  }

#}

##################
#----MEASURES----#
##################

#{
  measure: count {
    type: count
    hidden: yes
    drill_fields: [details*]
  }
#}

}
