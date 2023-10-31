view: fact_integrations_org_activity {
  sql_table_name: "DBT_PRODUCT"."FACT_INTEGRATIONS_ORG_ACTIVITY"
    ;;

  dimension_group: activity_month {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ACTIVITY_MONTH" ;;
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

  dimension: has_new_1st_integration {
    type: yesno
    sql: ${TABLE}."HAS_NEW_1ST_INTEGRATION" ;;
    description: "True if organization in the activity month has 1+ integrations and didn't have any integrations in the previous month."
  }

  dimension: has_new_1st_active_integration {
    type: yesno
    sql: ${TABLE}."HAS_NEW_1ST_ACTIVE_INTEGRATION" ;;
    description: "True if organization in the activity month has 1+ activated integrations and didn't have any active integrations in the previous month."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: ats_integrations {
    type: string
    sql: ${TABLE}."ATS_INTEGRATIONS" ;;
    description: "List between commas all the different types of ATS integrations."

  }

  dimension: bookkeeping_integrations {
    type: string
    sql: ${TABLE}."BOOKKEEPING_INTEGRATIONS" ;;
    description: "List between commas all the different types of bookkeeping integrations."
  }

  dimension: communications_integrations {
    type: string
    sql: ${TABLE}."COMMUNICATIONS_INTEGRATIONS" ;;
    description: "List between commas all the different types of communications integrations."
  }

  dimension: expense_integrations {
    type: string
    sql: ${TABLE}."EXPENSE_INTEGRATIONS" ;;
    description: "List between commas all the different types of expense integrations."
  }

  dimension: hris_integrations {
    type: string
    sql: ${TABLE}."HRIS_INTEGRATIONS" ;;
    description: "List between commas all the different types of HRIS integrations."
  }

  dimension: sso_integrations {
    type: string
    sql: ${TABLE}."SSO_INTEGRATIONS" ;;
    description: "List between commas all the different types of SSO integrations."
  }

  dimension: calendar_integrations {
    type: string
    sql: ${TABLE}."CALENDAR_INTEGRATIONS" ;;
    description: "List between commas all the different types of calendar integrations."
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
