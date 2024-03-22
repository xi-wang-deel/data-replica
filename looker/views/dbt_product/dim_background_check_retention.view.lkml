view: dim_background_check_retention {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.dim_background_check_retention
    -- if prod -- analytics.dbt_product.dim_background_check_retention
    ;;

  dimension: background_checks_retention_id {
    type: string
    primary_key:yes
    sql: ${TABLE}."BACKGROUND_CHECKS_RETENTION_ID" ;;
  }

  dimension_group: first_month {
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
    sql: ${TABLE}."FIRST_MONTH" ;;
  }

  dimension: month_returning_orgs {
    type: number
    sql: ${TABLE}."MONTH_NUMBER_ORGS" ;;
  }

  dimension: months {
    type: number
    sql: ${TABLE}."MONTHS" ;;
  }

  dimension: new_organizations {
    type: number
    sql: ${TABLE}."NUMBER_ORGS" ;;
  }

  dimension: percentage_orgs {
    type: number
    sql: ${TABLE}."PERCENTAGE_ORGS" ;;
  }

##### MEASURES #####

  measure: count {
    type: count
    drill_fields: []
  }

  measure: percentage_organizations {
    type: average
    drill_fields: []
    sql: ${percentage_orgs} ;;
  }
}
