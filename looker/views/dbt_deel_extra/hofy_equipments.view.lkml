view: fact_hofy_equipments {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_extra.hofy_equipments
    -- if prod -- analytics.dbt_deel_extra.hofy_equipments
    ;;

  dimension: hofy_equipment_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."HOFY_EQUIPMENT_ID" ;;
  }


  dimension: assignment_id {
    type: string
    sql: ${TABLE}."ASSIGNMENT_ID" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: order_is_placed {
    type: yesno
    sql: ${assignment_id} is not null;;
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
    sql: ${TABLE}."CREATED_AT";;
  }

  dimension: rental_term {
    type: string
    sql: ${TABLE}."RENTAL_TERM" ;;
  }

  dimension: brand {
    type: string
    sql: ${TABLE}."BRAND" ;;
  }

  dimension: product_name {
    type: string
    sql: ${TABLE}."PRODUCT_NAME" ;;
  }

  dimension: product_category {
    type: string
    sql: ${TABLE}."CATEGORY" ;;
  }

  dimension: order_status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}."UPDATED_AT";;
  }

  dimension: variant_id {
    type: string
    sql: ${TABLE}."VARIANT_ID" ;;
  }

  measure: count_equipments {
    type: count
    drill_fields: []
  }

  measure: count_distinct_contracts {
    type: count_distinct
    sql:  ${contract_id} ;;
    drill_fields: [contract_id]
  }
}
