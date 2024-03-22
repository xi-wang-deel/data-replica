view: tax_form_1099 {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.tax_form_1099
    -- if prod -- analytics.dbt_product.tax_form_1099
    ;;
  drill_fields: [tax_form_1099_id]

  dimension: tax_form_1099_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."TAX_FORM_1099_ID" ;;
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

  dimension_group: deleted {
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
    sql: CAST(${TABLE}."DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: form_id {
    type: string
    sql: ${TABLE}."FORM_ID" ;;
  }

  dimension: tax_form_id {
    type: number
    # hidden: yes
    sql: ${TABLE}."TAX_FORM_ID" ;;
  }

  dimension: tax_form_status {
    type: string
    sql: ${TABLE}."TAX_FORM_STATUS" ;;
  }

  dimension: tax_year {
    type: number
    sql: ${TABLE}."TAX_YEAR" ;;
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
    drill_fields: [tax_form_1099_id, tax_forms.tax_form_id]
  }
}
