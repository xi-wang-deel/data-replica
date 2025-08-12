view: fact_treasury_transactions {
  sql_table_name:
    -- if dev -- dev_analytics.treasury.fact_treasury_transactions
    -- if prod -- analytics.treasury.fact_treasury_transactions
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:12/11/23;;
## Updated date:12/11/23;;
## Description:'Table with all TMS transactions';;

#}

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [creator_type, provider, creator_type, creator_email,reconciliation_id, is_reconciled_within_window]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: financial_transaction_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.financial_transaction_id ;;
    description: "PK"
    group_label: " IDs"
  }

  dimension: financial_account_id {
    type: number
    sql: ${TABLE}.financial_account_id ;;
    description: "Unique identifier of each TMS financial account"
    group_label: " IDs"
  }

  dimension: reconciliation_id {
    type: number
    sql: ${TABLE}.reconciliation_id ;;
    description: "Unique identifier of each TMS Reconciliation"
    group_label: " IDs"
  }

  dimension: provider_ref {
    type: string
    sql: ${TABLE}.provider_ref ;;
    description: "Unique reference to each provider"
  }

  dimension: account_no {
    type: string
    sql: ${TABLE}.account_no ;;
    description: "Shows the account number"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Shows the transaction currency"
  }

  dimension: creator_type {
    type: string
    sql: ${TABLE}.creator_type ;;
    description: "Describes if the balance was created by system or manually"
  }

  dimension: creator_email {
    type: string
    sql: ${TABLE}.creator_email ;;
    description: "Shows the transaction creator email"
  }

  dimension: description {
    type: string
    sql: ${TABLE}.description ;;
    description: "Gives more details about the transaction"
  }

  dimension: provider {
    type: string
    sql: ${TABLE}.provider ;;
    description: "Shows the provider name"
  }

  dimension: direction {
    type: string
    sql: ${TABLE}.direction ;;
    description: "Describes the transaction movement (payin or payout):
            1.INCOMING
            2.OUTGOING"
  }

  dimension: counter_party_currency {
    type: string
    sql: ${TABLE}.counter_party_currency ;;
    description: "Shows the counter party currency in the transaction"
  }

  dimension: provider_tax_fee_currency {
    type: string
    group_label: " LC"
    sql: ${TABLE}.provider_tax_fee_currency ;;
    description: ""
  }

  dimension: amount {
    type: number
    group_label: " LC"
    value_format_name: decimal_2
    sql: ${TABLE}.amount ;;
    description: "Shows the transaction amount"
  }

  dimension: usd_amount {
    type: number
    group_label: " USD"
    value_format_name: decimal_2
    sql: round(${TABLE}."USD_AMOUNT",2);;
    description: "Shows the transaction amount in USD"
  }

  dimension: fee {
    type: string
    group_label: " LC"
    value_format_name: decimal_3
    sql: ${TABLE}.fee ;;
    description: "Shows the transaction fee"
  }

  dimension: tax_fee {
    type: number
    group_label: " LC"
    value_format_name: decimal_3
    sql: ${TABLE}.tax_fee ;;
    description: ""
  }

  dimension: market_fx_rate {
    type: number
    group_label: " FX"
    value_format_name: decimal_3
    sql: ${TABLE}.market_fx_rate ;;
    description: ""
  }

  dimension: provider_tax_fee {
    type: number
    group_label: " LC"
    value_format_name: decimal_3
    sql: ${TABLE}.provider_tax_fee ;;
    description: ""
  }

  dimension: counter_party_amount {
    type: number
    group_label: " LC"
    value_format_name: decimal_2
    sql: ${TABLE}.counter_party_amount ;;
    description: "Shows the counter party amount in the transaction"
  }

  dimension: provider_official_fx_rate {
    type: number
    group_label: " FX"
    value_format_name: decimal_3
    sql: ${TABLE}.provider_official_fx_rate ;;
    description: ""
  }

  dimension: provider_fx_rate {
    type: number
    group_label: " FX"
    value_format_name: decimal_3
    sql: ${TABLE}.provider_fx_rate ;;
    description: "Exchange rate of the transaction from provider"
  }

  dimension: provider_rate {
    type: number
    group_label: " FX"
    value_format_name: decimal_3
    sql: ${TABLE}.provider_rate ;;
    description: ""
  }

  dimension: is_last_transaction_per_financial_account {
    type: yesno
    sql: ${TABLE}.is_last_transaction_per_financial_account ;;
    description: ""
  }

  dimension: is_reconciled_within_window {
    type: yesno
    sql: ${TABLE}.is_reconciled_within_window ;;
    description: "The is_reconciled status 7 days after the reconciliation_created_at"
  }

  dimension_group: reconciliation_created_at {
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
    sql: ${TABLE}.reconciliation_created_at ;;
    description: "Reconciliation created_at date from 'deel_treasury.reconciliations'"
  }

  dimension_group: created {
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
    description: "Timestamp for financial account creation"
  }

  dimension_group: deleted {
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
    sql: ${TABLE}.deleted_at ;;
    description: "Timestamp for financial account deletion"
  }

  dimension_group: uploaded_at {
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
    sql: ${TABLE}.uploaded_at ;;
    description: ""
  }

  dimension_group: transaction_value {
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
    sql: ${TABLE}.transaction_value_date ;;
    description: "Date that is used by banks to build the Closing Ledger Balance"
  }

  dimension_group: transaction_as_of {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.transaction_as_of_date ;;
    description: "Date that is used by banks to build the EOD Closing Available Balance"
  }

  dimension_group: transaction_as_of_time {
    type: time
    timeframes: [
      raw,
      time,
      date
    ]
    sql: ${TABLE}.transaction_as_of_date_time ;;
    description: "Date that is used by banks to build the EOD Closing Available Balance, with date time"
  }

#}

##################
#----MEASURES----#
##################

#{
  measure: count {
    hidden: yes
    type: count
    drill_fields: [detail*]
  }

#}

}
