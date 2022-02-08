view: dim_partnerships_manager {
  sql_table_name: "DBT_SALES"."DIM_PARTNERSHIPS_MANAGER"
    ;;

  dimension: partner_ref_code {
    type: string
    primary_key: yes
    sql: ${TABLE}."PARTNER_REF_CODE" ;;
  }

  dimension: partnerships_manager {
    type: string
    sql: ${TABLE}."PARTNERSHIPS_MANAGER" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
