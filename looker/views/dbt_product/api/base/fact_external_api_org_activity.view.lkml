view: fact_external_api_org_activity {
  sql_table_name: "DBT_PRODUCT"."FACT_EXTERNAL_API_ORG_ACTIVITY"
    ;;

  dimension_group: activity_month {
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
    sql: ${TABLE}."ACTIVITY_MONTH" ;;
  }

  dimension: api_calls_count {
    type: number
    sql: ${TABLE}."API_CALLS_COUNT" ;;
  }

  dimension: is_org_using_api {
    type: yesno
    sql: ${TABLE}."IS_ORG_USING_API" ;;
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}."ORGANIZATION_NAME" ;;
  }

  dimension: resource_list {
    type: string
    sql: ${TABLE}."RESOURCE_LIST" ;;
  }

  measure: count {
    type: count
    drill_fields: [organization_name]
  }
}
