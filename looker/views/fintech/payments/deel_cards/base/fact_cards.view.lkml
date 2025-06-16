view: fact_cards {
  sql_table_name:
    -- if dev -- dev_analytics.deel_cards.fact_cards
    -- if prod -- analytics.deel_cards.fact_cards
    ;;

  drill_fields: [card_transaction_id]

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  dimension: card_transaction_id {
    type: number
    sql: ${TABLE}."CARD_TRANSACTION_ID" ;;
    primary_key: yes
  }

  dimension: card_id {
    type: number
    sql: ${TABLE}."CARD_ID" ;;
    description: "Link to dim_cards."
  }

  dimension: worker_id {
    type: string
    sql: ${TABLE}."WORKER_ID" ;;
    description: "Link to dim_contractor."
  }

  dimension_group: created_at {
    type: time
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension_group: updated_at {
    type: time
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  dimension: transaction_currency {
    type: string
    sql: ${TABLE}."TRANSACTION_CURRENCY" ;;
  }

  dimension: transaction_amount {
    type: number
    sql: ${TABLE}."TRANSACTION_AMOUNT" ;;
  }

  dimension: account_currency {
    type: string
    sql: ${TABLE}."ACCOUNT_CURRENCY" ;;
    description: "All card accounts are in USD."
  }

  dimension: account_amount {
    type: number
    sql: ${TABLE}."ACCOUNT_AMOUNT" ;;
    description: "Amount charged to card account (USD)."
  }

  dimension_group: transaction_at {
    type: time
    sql: ${TABLE}."TRANSACTION_AT" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
    description: "pos_tx (transaction_, withdrawal, deposit, fee, refund."
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
    description: "Approved or declined."
  }

  dimension: declined_reason {
    type: string
    sql: ${TABLE}."DECLINE_REASON" ;;
  }

  dimension: auth_code {
    type: string
    sql: ${TABLE}."AUTH_CODE" ;;
  }

  dimension: merchant_country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."MERCHANT_COUNTRY" ;;
  }

  dimension: merchant_city {
    type: string
    sql: ${TABLE}."MERCHANT_CITY" ;;
  }

  dimension: merchant_id {
    type: string
    sql: ${TABLE}."MERCHANT_ID" ;;
  }

  dimension: merchant_name {
    type: string
    sql: ${TABLE}."MERCHANT_NAME" ;;
  }

  dimension: transaction_type {
    type: string
    sql: ${TABLE}."TRANSACTION_TYPE" ;;
    description: "In-person or digital."
  }

  dimension: acquirer_country_code {
    type: string
    sql: ${TABLE}."ACQUIRER_COUNTRY_CODE" ;;
  }

  dimension: mcc {
    type: string
    sql: ${TABLE}."MCC" ;;
    description: "Merchant category code used to get the combined_description and irs_description."
  }

  dimension: combined_description {
    type: string
    sql: ${TABLE}."COMBINED_DESCRIPTION" ;;
  }

  dimension: irs_description {
    type: string
    sql: ${TABLE}."IRS_DESCRIPTION" ;;
  }

  dimension: is_irs_reportable {
    type: string
    sql: ${TABLE}."IS_IRS_REPORTABLE" ;;
  }

  dimension: card_issuer {
    hidden: yes  # we have this field in dim_cards
    type: string
    sql: ${TABLE}."CARD_ISSUER" ;;
    description: "Card issuer. E.g. NIUM, AWX, etc"
  }

  dimension: is_expense_card {
    type: yesno
    sql: ${TABLE}."IS_EXPENSE_CARD" ;;
    description: "Boolean if the transaction is related to an expense card"
  }

  measure: total_transactions {
    type: sum
    sql: case
          when ${type} in ('pos_tx') then 1
          else 0
        end;;
    drill_fields: [worker_id, status]
  }

  measure: total_approved_transactions {
    type: sum
    sql: case
          when ${type} = 'pos_tx' and ${status} = 'approved' then 1
          else 0
        end;;
    drill_fields: [worker_id, status]
  }

  measure: total_transaction_amount_usd {
    type: sum
    sql: case
          when ${type} in ('pos_tx') then ${account_amount}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [worker_id, status]
  }

  measure: total_approved_transaction_amount_usd {
    type: sum
    sql: case
          when ${type} = 'pos_tx' and ${status} = 'approved' then ${account_amount}
          else 0
        end;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [worker_id, status]
  }


  measure: total_distinct_users {
    type: count_distinct
    sql: ${worker_id};;
    drill_fields: [worker_id, status]
  }

  measure: total_distinct_cards {
    type: count_distinct
    sql: ${card_id};;
    drill_fields: [worker_id, status]
  }

  set: detail {
    fields: [
      card_transaction_id,
      card_id,
      worker_id,
      created_at_time,
      updated_at_time,
      transaction_currency,
      transaction_amount,
      account_currency,
      account_amount,
      type,
      status,
      declined_reason,
      auth_code,
      merchant_country,
      merchant_city,
      merchant_id,
      transaction_type,
      acquirer_country_code,
      mcc,
      combined_description,
      irs_description,
      is_irs_reportable,
      is_expense_card
    ]
  }
}
