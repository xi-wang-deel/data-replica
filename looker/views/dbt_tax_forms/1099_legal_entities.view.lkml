view: 1099_legal_entities {
  sql_table_name: "DBT_PRODUCT"."FACT_TAX_1099_LEGAL_ENTITIES";;

  dimension: legal_entity_id {
    type: number
    primary_key: yes
    #hidden:  yes
    sql: ${TABLE}."LEGAL_ENTITY_ID" ;;
    description: "Indicates Legal Entity ID"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_NAME" ;;
    description: "Indicates Legal Entity Name"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
    description: "Indicates Org ID"
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}."ORGANIZATION_NAME" ;;
    description: "Indicates Org Name"
  }

  dimension: client_name {
    type: string
    sql: ${TABLE}."CLIENT_NAME" ;;
    description: "Indicates Client Name"
  }

  dimension: client_email {
    type: string
    sql: ${TABLE}."CLIENT_EMAIL" ;;
    description: "Indicates Client EMAIL"
  }

  dimension: tax_year {
    type: string
    sql: ${TABLE}."TAX_YEAR" ;;
    description: "Indicates Tax Year Presented"
  }

  dimension: legal_entity_overall_status {
    type: string
    sql: ${TABLE}."LE_OVERALL_STATUS" ;;
    description: "Indicates Legal Entity Overall Status for the presented Tax Year"
  }

  dimension: legal_entity_all_status {
    type: string
    hidden:  yes
    sql: ${TABLE}."ARRAY_ALL_STATUSES" ;;
    description: "ARRAY with  all forms Statuses for the presented Tax Year"
  }

  dimension: total_forms {
    type: number
    sql: ${TABLE}."TOTAL_FORMS" ;;
    description: "Amount of  all forms presented for the Tax Year"
  }

  dimension: total_us_contractors {
    type: number
    sql: ${TABLE}."TOTAL_US_CONTRACTORS" ;;
    description: "Total US contractors tue LE should file for the presented Tax Year"
  }

  dimension_group: le_overall_submission_at {
    type: time
    timeframes: [
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."OVERALL_SUBMISSION_AT" ;;
    description: "LE Submission Completion Date"
  }

  measure: count {
    type: count
  }

  measure: count_distinct {
    type: count_distinct
    sql: ${legal_entity_id}  ;;
  }



}
