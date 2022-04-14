view: dim_legal_entity {
  sql_table_name: "DBT_POSTGRES_RDS"."DIM_LEGAL_ENTITY"
    ;;


  dimension: legal_entity_id {
    primary_key: yes
    hidden:  yes
    type: number
    sql: ${TABLE}."LEGAL_ENTITY_ID" ;;
  }

  dimension: organization_id {
    type: number
    hidden:  yes
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_NAME" ;;
  }

  dimension: legal_type {
    type: string
    sql: ${TABLE}."LEGAL_TYPE" ;;
  }

  dimension: registration_number {
    type: string
    sql: ${TABLE}."REGISTRATION_NUMBER" ;;
  }

  dimension: vat_id {
    type: string
    sql: ${TABLE}."VAT_ID" ;;
  }

  dimension: is_deel_shield {
    type: yesno
    sql: ${TABLE}."IS_DEEL_SHIELD" ;;
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}."COUNTRY_CODE" ;;
  }

  dimension: province {
    type: string
    sql: ${TABLE}."PROVINCE" ;;
  }

  dimension: city {
    type: string
    sql: ${TABLE}."CITY" ;;
  }

  measure: count {
    type: count
    drill_fields: [legal_entity_name]
  }
}
