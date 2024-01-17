view: fact_eor_health_providers {
  sql_table_name: "DBT_EOR"."FACT_EOR_HEALTH_PROVIDERS"
    ;;

  dimension: eor_id {
    type: number
    sql: ${TABLE}."EOR_ID" ;;
    hidden: yes
  }

  dimension: health_provider_id {
    type: number
    sql: ${TABLE}."HEALTH_PROVIDER_ID" ;;
    hidden: yes
  }

}
