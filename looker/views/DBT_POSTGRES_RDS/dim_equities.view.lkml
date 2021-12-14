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

  dimension: organization_id {
    type: string
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: company_name {
    type: string
    sql: ${TABLE}."COMPANY_NAME" ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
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

  dimension: vesting_total_months {
    type: number
    sql: ${TABLE}."VESTING_TOTAL_MONTHS" ;;
  }

  dimension: vesting_cliff_months {
    type: number
    sql: ${TABLE}."VESTING_CLIFF_MONTHS" ;;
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

  dimension_group: granted {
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
    sql: CAST(${TABLE}."GRANTED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: vesting_start {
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
    sql: CAST(${TABLE}."VESTING_STARTED_AT" AS TIMESTAMP_NTZ) ;;
  }

  measure: count {
    type: count
    drill_fields: [id,client_id,contractor_id,status,amount,stocks_number,company_name]
  }

  measure: count_distinct_id {
    type: count_distinct
    sql: ${id} ;;
    drill_fields: [id,client_id,contractor_id,status,amount,stocks_number,company_name]
  }

  measure: avg_amount {
    type: average
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${amount} ;;
    drill_fields: [id,client_id,client.name,contractor_id, contractor.name,status,amount,stocks_number,company_name]
  }

  measure: count_distinct_clients {
    type: count_distinct
    sql: ${client_id} ;;
    drill_fields: [client_id, client.name]
    }

  measure: count_distinct_contractors {
    type: count_distinct
    sql: ${contractor_id} ;;
    drill_fields: [contractor_id]
  }

  measure: count_distinct_contracts {
    type: count_distinct
    sql: ${contract_id} ;;
    drill_fields: [contract_id]
  }

  measure: average {
    type: average
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    drill_fields: [id, client_id,client.name,contractor_id,status,amount,stocks_number,company_name]
  }


}
