view: fact_country_employer_checks {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_eor.fact_country_employer_checks
    -- if prod -- analytics.dbt_eor.fact_country_employer_checks
    ;;

  dimension: are_docs_required {
    type: yesno
    sql: ${TABLE}."ARE_DOCS_REQUIRED" ;;
  }

  dimension: category {
    type: string
    sql: ${TABLE}."CATEGORY" ;;
  }

  dimension: check_id {
    type: number
    sql: ${TABLE}."CHECK_ID" ;;
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}."IS_ACTIVE" ;;
  }

  dimension_group: item_created {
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
    sql: CAST(${TABLE}."ITEM_CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: item_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."ITEM_ID" ;;
  }

  dimension: item_status {
    type: string
    sql: ${TABLE}."ITEM_STATUS" ;;
  }

  dimension_group: item_updated {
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
    sql: CAST(${TABLE}."ITEM_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: other_description {
    type: string
    sql: ${TABLE}."OTHER_DESCRIPTION" ;;
  }

  dimension: stage {
    type: string
    sql: ${TABLE}."STAGE" ;;
  }

  dimension: title {
    type: string
    sql: ${TABLE}."TITLE" ;;
  }

  dimension: work_visa_applies {
    type: yesno
    sql: ${TABLE}."WORK_VISA_APPLIES" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
