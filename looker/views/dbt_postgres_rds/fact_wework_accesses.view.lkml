view: fact_wework_accesses {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_WEWORK_ACCESSES"
    ;;
  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: number
    sql: ${TABLE}."ID" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension_group: created_at {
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
    sql: ${TABLE}."CREATED_AT";;
  }

  dimension: jira_ticket_id {
    type: number
    sql: ${TABLE}."JIRA_TICKET_ID" ;;
  }

  dimension: jira_ticket_key {
    type: string
    sql: ${TABLE}."JIRA_TICKET_KEY" ;;
  }

  dimension: jira_ticket_type {
    type: string
    sql: ${TABLE}."JIRA_TICKET_TYPE" ;;
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}."UPDATED_AT";;
  }

  measure: count_wework_passes {
    type: count_distinct
    sql: ${TABLE}."ID" ;;
    drill_fields: [id]
  }

  measure: count_distinct_contracts {
    type: count_distinct
    sql: ${TABLE}."CONTRACT_ID"
    drill_fields: [contract_id];;
  }


}
