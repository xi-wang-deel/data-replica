view: fact_wework_accesses {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_extra.dim_coworking_accesses
    -- if prod -- analytics.dbt_deel_extra.dim_coworking_accesses
    ;;

  drill_fields: [id]

  dimension: id {
    label: "WeWork ID"
    primary_key: yes
    type: number
    sql: ${TABLE}."COWORKING_ACCESS_ID" ;;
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
    label: "Count WeWork IDs"
    type: count_distinct
    sql: ${TABLE}."COWORKING_ACCESS_ID" ;;
    drill_fields: [id]
  }

  measure: count_distinct_contracts {
    type: count_distinct
    sql: ${TABLE}."CONTRACT_ID";;
    drill_fields: [contract_id]
  }


}
