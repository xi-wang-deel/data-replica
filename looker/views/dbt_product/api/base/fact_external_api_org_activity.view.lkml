view: fact_external_api_org_activity {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.fact_external_api_org_activity
    -- if prod -- analytics.dbt_product.fact_external_api_org_activity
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

  dimension: is_org_using_api_deel_engage {
    type: yesno
    sql: ${TABLE}."IS_ORG_USING_API_DEEL_ENGAGE" ;;
    description: "If the org is doing calls to the endpoint /rest/v1/engage ."
  }

  dimension: is_org_using_api_not_deel_engage {
    type: yesno
    sql: ${TABLE}."IS_ORG_USING_API_NOT_DEEL_ENGAGE" ;;
    description: "If the org is doing calls to an endpoint that is not /rest/v1/engage ."
  }

  dimension: direct_or_indirect_org_using_api {
    type: string
    sql: case when ${is_org_using_api_deel_engage} AND not ${is_org_using_api_not_deel_engage} then 'only indirect'
              when not ${is_org_using_api_deel_engage} AND ${is_org_using_api_not_deel_engage} then 'only direct'
              when ${is_org_using_api_deel_engage} AND ${is_org_using_api_not_deel_engage} then 'both'
              end;;
    description: "Takes values only indirect, only direct or both, depending on whether the org only uses deel engage in that month (only indirect), only uses not deel engage endpoint (only direct) or both."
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
