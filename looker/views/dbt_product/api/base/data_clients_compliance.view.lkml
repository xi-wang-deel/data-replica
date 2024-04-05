view: data_clients_compliance {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.data_clients_compliance
    -- if prod -- analytics.dbt_product.data_clients_compliance
    ;;

  dimension: client_id {
    type: string
    primary_key: yes
    sql: ${TABLE}."CLIENT_ID" ;;
    description: "Primary key"
  }
  dimension: consumer_id {
    type: string
    sql: ${TABLE}."CONSUMER_ID" ;;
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
    sql: ${TABLE}."CREATED_AT" ;;
  }
  dimension: app_name {
    type: string
    sql: ${TABLE}."NAME" ;;
    description: "The name of app."
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
    description: "Status of a client."
  }
  dimension_group: updated {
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
    sql: ${TABLE}."UPDATED_AT" ;;
  }
  measure: count {
    type: count
    drill_fields: [app_name]
    description: "The number of apps"
  }
}
