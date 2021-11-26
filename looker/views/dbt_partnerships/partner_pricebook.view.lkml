view: partner_pricebook {
  sql_table_name: "DBT_PARTNERSHIPS"."PARTNER_PRICEBOOK"
    ;;

  dimension: partner_ref_code {
    type: string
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
