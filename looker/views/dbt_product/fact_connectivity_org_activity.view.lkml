view: fact_connectivity_org_activity {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.fact_connectivity_org_activity
    -- if prod -- analytics.dbt_product.fact_connectivity_org_activity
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

  dimension: surrogate_primary_key {
    type: string
    sql: concat(${activity_month_month}, ${organization_id}) ;;
    hidden: yes
    primary_key: yes
  }

  dimension: is_org_connected {
    type: yesno
    sql: ${TABLE}."IS_ORG_CONNECTED" ;;
    description: "Always True based on the model design."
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

  dimension: is_org_using_api {
    type: yesno
    sql: ${TABLE}."IS_ORG_USING_API" ;;
    description: "True if organization did API calls during activity month."
  }

  # integration type specific dimensions

  dimension: ats_integrations {
    type: string
    sql: ${TABLE}."ATS_INTEGRATIONS" ;;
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

  dimension: equity_integrations {
    type: string
    sql: ${TABLE}."EQUITY_INTEGRATIONS" ;;
    description: "List between commas all the different types of equity integrations."
  }

  dimension: category_first_integration {
    type: string
    sql: ${TABLE}."CATEGORY_FIRST_INTEGRATION" ;;
    description: "Category of the first integration the organization integrated in that month."
  }

  dimension: category_first_active_integration {
    type: string
    sql: ${TABLE}."CATEGORY_FIRST_ACTIVE_INTEGRATION" ;;
    description: "Category of the first integration the organization activated in that month."
  }

  dimension: type_first_integration {
    type: string
    sql: ${TABLE}."TYPE_FIRST_INTEGRATION" ;;
    description: "Type of the first integration the organization integrated in that month."
  }

  dimension: type_first_active_integration {
    type: string
    sql: ${TABLE}."TYPE_FIRST_ACTIVE_INTEGRATION" ;;
    description: "Type of the first integration the organization activated in that month."
  }

  dimension: has_active_ats_integration {
    type: yesno
    sql: ${TABLE}."HAS_ACTIVE_ATS_INTEGRATION" ;;
    description: "True if organization currently has 1+ ATS activated integration that is not deleted."
  }

  dimension: has_active_bookkeeping_integration {
    type: yesno
    sql: ${TABLE}."HAS_ACTIVE_BOOKKEEPING_INTEGRATION" ;;
    description: "True if organization currently has 1+ bookkeeping activated integration that is not deleted."
  }

  dimension: has_active_communications_integration {
    type: yesno
    sql: ${TABLE}."HAS_ACTIVE_COMMUNICATIONS_INTEGRATION" ;;
    description: "True if organization currently has 1+ communications activated integration that is not deleted."
  }

  dimension: has_active_expense_integration {
    type: yesno
    sql: ${TABLE}."HAS_ACTIVE_EXPENSE_INTEGRATION" ;;
    description: "True if organization currently has 1+ expense activated integration that is not deleted."
  }

  dimension: has_active_hris_integration {
    type: yesno
    sql: ${TABLE}."HAS_ACTIVE_HRIS_INTEGRATION" ;;
    description: "True if organization currently has 1+ hris activated integration that is not deleted."
  }

  dimension: has_active_sso_integration {
    type: yesno
    sql: ${TABLE}."HAS_ACTIVE_SSO_INTEGRATION" ;;
    description: "True if organization currently has 1+ sso activated integration that is not deleted."
  }

  dimension: has_active_calendar_integration {
    type: yesno
    sql: ${TABLE}."HAS_ACTIVE_CALENDAR_INTEGRATION" ;;
    description: "True if organization currently has 1+ calendar activated integration that is not deleted."
  }

  dimension: has_active_equity_integration {
    type: yesno
    sql: ${TABLE}."HAS_ACTIVE_EQUITY_INTEGRATION" ;;
    description: "True if organization currently has 1+ equity activated integration that is not deleted."
  }

  # measures

  measure: count {
    type: count
    drill_fields: []
  }
}
