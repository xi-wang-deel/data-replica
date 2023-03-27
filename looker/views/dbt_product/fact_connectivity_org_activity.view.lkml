view: fact_connectivity_org_activity {
  sql_table_name: "DBT_PRODUCT"."FACT_CONNECTIVITY_ORG_ACTIVITY"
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

  dimension: api_resource_list {
    type: string
    sql: ${TABLE}."API_RESOURCE_LIST" ;;
  }

  dimension: ats_integrations {
    type: string
    sql: ${TABLE}."ATS_INTEGRATIONS" ;;
  }

  dimension: bookkeeping_integrations {
    type: string
    sql: ${TABLE}."BOOKKEEPING_INTEGRATIONS" ;;
  }

  dimension: communications_integrations {
    type: string
    sql: ${TABLE}."COMMUNICATIONS_INTEGRATIONS" ;;
  }

  dimension: expense_integrations {
    type: string
    sql: ${TABLE}."EXPENSE_INTEGRATIONS" ;;
  }

  dimension: hris_integrations {
    type: string
    sql: ${TABLE}."HRIS_INTEGRATIONS" ;;
  }

  dimension: is_org_connected {
    type: yesno
    sql: ${TABLE}."IS_ORG_CONNECTED" ;;
  }

  dimension: is_org_integrated {
    type: yesno
    sql: ${TABLE}."IS_ORG_INTEGRATED" ;;
  }

  dimension: is_org_using_api {
    type: yesno
    sql: ${TABLE}."IS_ORG_USING_API" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: sso_integrations {
    type: string
    sql: ${TABLE}."SSO_INTEGRATIONS" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
