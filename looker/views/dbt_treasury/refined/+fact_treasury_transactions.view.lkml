include: "/looker/views/dbt_treasury/base/fact_treasury_transactions.view.lkml"

view: +fact_treasury_transactions {

  ###### DIMENSION OVERRIDE ##########

  dimension: financial_transaction_id {
    primary_key: yes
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

  dimension: fee_usd {
    type: number
    sql: ${TABLE}."FEE" * (round(${TABLE}."USD_AMOUNT",2)/nullif(${TABLE}."AMOUNT",0)) ;;
  }

  ####### CUSTOM MEASURES ##########

  measure: mismatches_sum {
    type: sum
    precision: 2
    sql: ${reconciliations_mismatch} ;;
    drill_fields: [detail*]
  }

  measure: sum_amount {
    type: sum_distinct
    value_format:"#,##0.00"
    sql: ${TABLE}."AMOUNT" ;;
    sql_distinct_key: ${financial_transaction_id} ;;
  }

  measure: sum_amount_usd {
    type: sum_distinct
    value_format:"#,##0.00"
    sql: ${TABLE}."USD_AMOUNT" ;;
    sql_distinct_key: ${financial_transaction_id} ;;
  }

  measure: sum_fee {
    type: sum_distinct
    value_format:"#,##0.00"
    sql: ${TABLE}."FEE" ;;
    sql_distinct_key: ${financial_transaction_id}  ;;
  }

  measure: sum_fee_usd {
    type: sum_distinct
    value_format:"#,##0.00"
    sql: ${TABLE}."FEE" * (round(${TABLE}."USD_AMOUNT",2)/nullif(${TABLE}."AMOUNT",0)) ;;
    sql_distinct_key: ${financial_transaction_id}  ;;
  }

  measure: sum_provider_fx_rate {
    type: sum_distinct
    value_format:"#,##0.00"
    sql: ${TABLE}."PROVIDER_FX_RATE" ;;
    sql_distinct_key: ${financial_transaction_id}  ;;
  }

  measure: sum_tax_fee {
    type: sum_distinct
    value_format:"#,##0.00"
    sql: ${TABLE}."TAX_FEE" ;;
    sql_distinct_key: ${financial_transaction_id} ;;
  }

}
