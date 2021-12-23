view: dim_treasury_deel_entity {
  sql_table_name: "DBT_TREASURY"."DIM_TREASURY_DEEL_ENTITY"
    ;;

  dimension: treasury_legal_entity_id {
    type: number
    primary_key: yes
    hidden: yes
    sql: ${TABLE}."TREASURY_LEGAL_ENTITY_ID" ;;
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

  dimension: owner_email {
    type: string
    sql: ${TABLE}."OWNER_EMAIL" ;;
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension: zip_code {
    type: zipcode
    sql: ${TABLE}."ZIP_CODE" ;;
  }

  dimension: address {
    type: string
    sql: ${TABLE}."ADDRESS" ;;
  }

  dimension: city {
    type: string
    sql: ${TABLE}."CITY" ;;
  }

  dimension: display_name {
    type: string
    sql: ${TABLE}."DISPLAY_NAME" ;;
  }

  dimension: legal_name {
    type: string
    sql: ${TABLE}."LEGAL_NAME" ;;
  }

  dimension: vat_id {
    type: string
    sql: ${TABLE}."VAT_ID" ;;
  }

  dimension: state {
    type: string
    sql: ${TABLE}."STATE" ;;
  }

  dimension: tax_code {
    type: string
    sql: ${TABLE}."TAX_CODE" ;;
  }

  measure: count {
    type: count
    drill_fields: [country, state]
  }
}
