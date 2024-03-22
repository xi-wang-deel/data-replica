view: fact_integrations_churn_and_retention {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.fact_integrations_churn_and_retention
    -- if prod -- analytics.dbt_product.fact_integrations_churn_and_retention
    ;;

  dimension_group: analyzed_month {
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
    sql: ${TABLE}."ANALYZED_MONTH" ;;
  }

  dimension_group: first_integrated {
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
    sql: CAST(${TABLE}."FIRST_INTEGRATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: is_churned_analyzed_month {
    type: yesno
    sql: ${TABLE}."IS_CHURNED_ANALYZED_MONTH" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
