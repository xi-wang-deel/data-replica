view: dim_equities {
  sql_table_name: "DBT_POSTGRES_RDS"."DIM_EQUITIES"
    ;;
  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: number
    sql: ${TABLE}."EQUITY_ID" ;;
  }

  dimension: client_id {
    type: string
    sql: ${TABLE}."CLIENT_ID" ;;
  }

  dimension: contractor_id {
    type: string
    sql: ${TABLE}."CONTRACTOR_ID" ;;
  }

  dimension: contract_id {
    type: string
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: stocks_number {
    type: number
    sql: ${TABLE}."STOCKS_NUMBER" ;;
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

  measure: count {
    type: count
    drill_fields: [id, client_id,contractor_id,status,amount,stocks_number,organization.company_name]
  }

  measure: average {
    type: average
    precision: 2
    value_format: "0.00"
    drill_fields: [id, client_id,contractor_id,status,amount,stocks_number, organization.company_name]
  }


}
