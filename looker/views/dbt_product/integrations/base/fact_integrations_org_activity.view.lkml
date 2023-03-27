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

  dimension: is_org_integrated {
    type: yesno
    sql: ${TABLE}."IS_ORG_INTEGRATED" ;;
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
