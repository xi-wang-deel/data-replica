view: dim_core_ops_country_owner {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_eor.dim_core_ops_country_owner
    -- if prod -- analytics.dbt_eor.dim_core_ops_country_owner
    ;;

  dimension: core_ops_country_owner_email {
    type: string
    sql: ${TABLE}."CORE_OPS_COUNTRY_OWNER_EMAIL" ;;
  }

  dimension: core_ops_country_owner_name {
    type: string
    sql: ${TABLE}."CORE_OPS_COUNTRY_OWNER_NAME" ;;
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension: country_code {
    type: string
    primary_key: yes
    sql: ${TABLE}."COUNTRY_CODE" ;;
  }
}
