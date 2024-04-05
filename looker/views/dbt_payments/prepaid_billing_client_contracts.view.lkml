view: prepaid_billing_client_contracts {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_payments.prepaid_billing_client_contracts
        -- if prod -- analytics.dbt_payments.prepaid_billing_client_contracts
    ;;

  drill_fields: [prepaid_billing_client_contract_id]

  dimension: prepaid_billing_client_contract_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."PREPAID_BILLING_CLIENT_CONTRACT_ID" ;;
  }

  dimension: amount_granted {
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}."AMOUNT_GRANTED" ;;
  }

  dimension_group: canceled {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CANCELED_AT" ;;
  }

  dimension: contract_pdf_url {
    type: string
    sql: ${TABLE}."CONTRACT_PDF_URL" ;;
  }

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension_group: end {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."END_DATE" ;;
  }

  dimension: contract_length_months {
    type: number
    sql: datediff('months', ${start_date}, ${end_date}) ;;
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: prepaid_amount_total {
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}."PREPAID_AMOUNT_TOTAL" ;;
  }

  dimension_group: start {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."START_DATE" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  ################
  #---MEASURES---#
  ################

  measure: count {
    type: count
    drill_fields: [prepaid_billing_client_contract_id]
  }

  measure: count_of_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [prepaid_billing_client_contract_id]
  }

  measure: sum_amount_granted {
    type: sum
    sql: ${amount_granted} ;;
    drill_fields: [prepaid_billing_client_contract_id]
  }

  measure: sum_prepaid_amount_total {
    type: sum
    sql: ${prepaid_amount_total} ;;
    drill_fields: [prepaid_billing_client_contract_id]
  }
}
