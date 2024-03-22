view: total_products_per_organization {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.total_products_per_organization
    -- if prod -- analytics.dbt_product.total_products_per_organization
    ;;

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension_group: date {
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
    sql: ${TABLE}."ORG_CREATED_AT_DATE" ;;
  }

  dimension: total_contractor_enabled {
    type: number
    sql: ${TABLE}."TOTAL_CONTRACTOR_ENABLED" ;;
  }

  dimension: total_deel_hr_enabled {
    type: number
    sql: ${TABLE}."TOTAL_DEEL_HR_ENABLED" ;;
  }

  dimension: total_eor_enabled {
    type: number
    sql: ${TABLE}."TOTAL_EOR_ENABLED" ;;
  }

  dimension: total_gp_enabled {
    type: number
    sql: ${TABLE}."TOTAL_GP_ENABLED" ;;
  }

  dimension: total_mobility_enabled {
    type: number
    sql: ${TABLE}."TOTAL_MOBILITY_ENABLED" ;;
  }

  dimension: total_shield_enabled {
    type: number
    sql: ${TABLE}."TOTAL_SHIELD_ENABLED" ;;
  }

  dimension: total_products_per_org {
    type: number
    sql: ${TABLE}."TOTAL_PRODUCTS_PER_ORG" ;;
  }


##### MEASURES #####


  measure: count {
    type: count
    drill_fields: []
  }

  measure: avg_products_per_organization {
    type: average
    label: "AVG Products Per Organization"
    value_format: "0.00"
    sql: ${total_products_per_org} ;;
    drill_fields: []
  }

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
  }

}
