
view: fact_treasury_transactions {
  sql_table_name: "DBT_TREASURY"."FACT_TREASURY_TRANSACTIONS"
    ;;

  dimension: financial_transaction_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."FINANCIAL_TRANSACTION_ID" ;;
  }

  dimension: account_no {
    type: string
    sql: ${TABLE}."ACCOUNT_NO" ;;
  }

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: attachments {
    type: string
    sql: ${TABLE}."ATTACHMENTS" ;;
  }

  dimension: counter_party_amount {
    type: number
    sql: ${TABLE}."COUNTER_PARTY_AMOUNT" ;;
  }

  dimension: counter_party_currency {
    type: string
    sql: ${TABLE}."COUNTER_PARTY_CURRENCY" ;;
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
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
    sql: CAST(${TABLE}."DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: creator_email {
    type: string
    sql: ${TABLE}."CREATOR_EMAIL" ;;
  }

  dimension: creator_type {
    type: string
    sql: ${TABLE}."CREATOR_TYPE" ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: direction {
    type: string
    sql: ${TABLE}."DIRECTION" ;;
  }

  dimension: explanation {
    type: string
    sql: ${TABLE}."EXPLANATION" ;;
  }

  dimension: external_financial_account_id {
    type: number
    sql: ${TABLE}."EXTERNAL_FINANCIAL_ACCOUNT_ID" ;;
  }

  dimension: fee {
    type: number
    sql: ${TABLE}."FEE" ;;
  }

  dimension: financial_account_id {
    type: number
    sql: ${TABLE}."FINANCIAL_ACCOUNT_ID" ;;
  }

  dimension: provider {
    type: string
    sql: ${TABLE}."PROVIDER" ;;
  }

  dimension: provider_ref {
    type: string
    sql: ${TABLE}."PROVIDER_REF" ;;
  }

  dimension: reconciliation_id {
    type: number
    sql: ${TABLE}."RECONCILIATION_ID" ;;
  }

  dimension: usd_amount {
    type: number
    sql: round(${TABLE}."USD_AMOUNT",2) ;;
  }

  dimension: data {
    type: string
    sql: ${TABLE}."DATA" ;;
  }


  ###### CUSTOM DIMENSIONS ##########


  dimension: reconciliations_mismatch {
    type: number
    sql:
        case
            when ${reconciliations.attachment_counter_party_currency} = ${counter_party_currency}
            then
            round(${counter_party_amount} - ${reconciliations.attachment_counter_party_amount},3)
            else 0
            end;;
  }



  ####### MEASURES ##########

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: mismatches_sum {
    type: sum
    precision: 2
    sql: ${reconciliations_mismatch} ;;
    drill_fields: [detail*]
  }

  measure: sum_amount {
    type: sum
    value_format:"#,##0.00"
    sql: ${TABLE}."AMOUNT" ;;
  }

  measure: sum_usd_amount {
    type: sum
    value_format:"#,##0.00"
    sql: ${TABLE}."USD_AMOUNT" ;;
  }


  ##############
  #---SET DETAIL---#
  ##############

  set: detail {
    fields: [creator_type, provider, creator_type, creator_email]
  }





}
