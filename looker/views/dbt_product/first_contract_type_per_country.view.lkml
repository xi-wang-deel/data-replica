view: first_contract_type_per_country {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.first_contract_type_per_country
    -- if prod -- analytics.dbt_product.first_contract_type_per_country
    ;;

  dimension: organization_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: unique_key {
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  dimension_group: activated_at {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."ACTIVATED_AT" ;;
  }

  dimension_group: eor_first_contract_activated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."EOR_FIRST_CONTRACT_ACTIVATED_AT" ;;
  }

  dimension_group: first_contract_activated_at {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."FIRST_CONTRACT_ACTIVATED_AT" ;;
  }

  dimension_group: gp_first_contract_activated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."GP_FIRST_CONTRACT_ACTIVATED_AT" ;;
  }

  dimension_group: hris_first_contract_activated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."HRIS_FIRST_CONTRACT_ACTIVATED_AT" ;;
  }

  dimension_group: ic_first_contract_activated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."IC_FIRST_CONTRACT_ACTIVATED_AT" ;;
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }

#### MEASURES ####

  measure: count {
    type: count
  }
}
