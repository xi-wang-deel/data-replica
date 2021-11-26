view: churn_and_retention_org_level_arr_quarterly_view_for_bod {
  sql_table_name: "DBT_SUCCESS"."CHURN_AND_RETENTION_ORG_LEVEL_ARR_QUARTERLY_VIEW"
    ;;

  dimension: activity_type {
    type: string
    sql: ${TABLE}."ACTIVITY_TYPE" ;;
  }

  dimension_group: analysed_quarter {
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
    sql: ${TABLE}."ANALYSED_QUARTER" ;;
  }

  measure: arr_at_the_beginning {
    type: sum
    sql: ${TABLE}."ARR_AT_THE_BEGINNING" ;;
  }

  measure: churned_arr {
    type: sum
    sql: ${TABLE}."CHURNED_ARR" ;;
  }

  measure: churned_orgs {
    type: sum
    sql: ${TABLE}."CHURNED_ORGS" ;;
  }

  measure: downsell_arr {
    type: sum
    sql: ${TABLE}."DOWNSELL_ARR" ;;
  }

  measure: downsell_orgs {
    type: sum
    sql: ${TABLE}."DOWNSELL_ORGS" ;;
  }

  measure: new_arr {
    type: sum
    sql: ${TABLE}."NEW_ARR" ;;
  }

  measure: new_orgs {
    type: sum
    sql: ${TABLE}."NEW_ORGS" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  measure: orgs_at_the_beginning {
    type: sum
    sql: ${TABLE}."ORGS_AT_THE_BEGINNING" ;;
  }

  measure: ratained_orgs {
    type: sum
    sql: ${TABLE}."RATAINED_ORGS" ;;
  }

  measure: retained_arr {
    type: sum
    sql: ${TABLE}."RETAINED_ARR" ;;
  }

  measure: upsell_arr {
    type: sum
    sql: ${TABLE}."UPSELL_ARR" ;;
  }

  measure: upsell_orgs {
    type: sum
    sql: ${TABLE}."UPSELL_ORGS" ;;
  }
}
