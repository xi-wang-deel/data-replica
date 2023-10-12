view: fact_connectivity_org_activity {
  sql_table_name: "DBT_PRODUCT"."FACT_CONNECTIVITY_ORG_ACTIVITY"
    ;;

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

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
    description: "The list of API logs resources."
  }

  dimension: surrogat_primary_key {
    type: string
    sql: concat(${activity_month_month}, ${organization_id}) ;;
    hidden: yes
    primary_key: yes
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
    description: "Always True if organization exists in table."
  }

  dimension: has_integration {
    type: yesno
    sql: ${TABLE}."HAS_INTEGRATION" ;;
    description: "True if organization currently has 1+ integration that is not deleted, even if it has not been activated."
  }

  dimension: has_active_integration {
    type: yesno
    sql: ${TABLE}."HAS_ACTIVE_INTEGRATION" ;;
    description: "True if organization currently has 1+ activated integration that is not deleted."
  }

  dimension: is_org_using_api {
    type: yesno
    sql: ${TABLE}."IS_ORG_USING_API" ;;
    description: "True if organization did API calls during activity month."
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
