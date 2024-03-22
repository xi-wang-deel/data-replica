view: dim_card_addresses {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_cards.dim_card_addresses
    -- if prod -- analytics.dbt_deel_cards.dim_card_addresses
    ;;

  dimension: address1 {
    type: string
    sql: ${TABLE}."ADDRESS1" ;;
  }

  dimension: address2 {
    type: string
    sql: ${TABLE}."ADDRESS2" ;;
  }

  dimension: address_id {
    type: number
    sql: ${TABLE}."ADDRESS_ID" ;;
  }

  dimension: city {
    type: string
    sql: ${TABLE}."CITY" ;;
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension: state {
    type: string
    sql: ${TABLE}."STATE" ;;
  }

  dimension: zip_code {
    type: string
    sql: ${TABLE}."ZIP_CODE" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
