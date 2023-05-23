view: master_country_teams {
  sql_table_name: "DBT_ADMIN"."MASTER_COUNTRY_TEAMS"
    ;;

  dimension: country_code {
    type: string
    sql: ${TABLE}."COUNTRY_CODE" ;;
  }

  dimension: country_name {
    type: string
    sql: ${TABLE}."COUNTRY_NAME" ;;
  }

  dimension: mobility_regional_lead {
    type: string
    sql: ${TABLE}."MOBILITY_REGIONAL_LEAD" ;;
  }

  dimension: mobility_specialists {
    type: string
    sql: ${TABLE}."MOBILITY_SPECIALISTS" ;;
  }

  dimension: region {
    type: string
    sql: ${TABLE}."REGION" ;;
  }

  dimension: row_id {
    type: number
    sql: ${TABLE}."ROW_ID" ;;
  }

  dimension: sub_region {
    type: string
    sql: ${TABLE}."SUB_REGION" ;;
  }

  dimension: visa_immigration_assessment {
    type: string
    sql: ${TABLE}."VISA_IMMIGRATION_ASSESSMENT" ;;
  }

  measure: count {
    type: count
    drill_fields: [country_name]
  }
}
