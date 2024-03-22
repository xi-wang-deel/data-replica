view: dim_background_check_accounts {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.dim_background_check_accounts
    -- if prod -- analytics.dbt_product.dim_background_check_accounts
    ;;

  dimension: background_check_account_id {
    type: number
    sql: ${TABLE}."BACKGROUND_CHECK_ACCOUNT_ID" ;;
  }

  dimension_group: created {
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: creator_id {
    type: number
    sql: ${TABLE}."CREATOR_ID" ;;
  }

  dimension: deleted_at {
    type: string
    sql: ${TABLE}."DELETED_AT" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: provider_status {
    type: yesno
    sql: ${TABLE}."PROVIDER_STATUS" ;;
  }

  dimension: reason {
    type: string
    sql: ${TABLE}."REASON" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension_group: updated {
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
