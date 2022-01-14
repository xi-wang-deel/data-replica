view: fact_edd2_screenings {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_EDD2_SCREENINGS"
    ;;

  dimension: additional_file_id {
    type: number
    sql: ${TABLE}."ADDITIONAL_FILE_ID" ;;
  }

  dimension: bank_account_file_id {
    type: number
    sql: ${TABLE}."BANK_ACCOUNT_FILE_ID" ;;
  }

  dimension: certificate_of_good_standing_file_id {
    type: number
    sql: ${TABLE}."CERTIFICATE_OF_GOOD_STANDING_FILE_ID" ;;
  }

  dimension: client_contractor_relationship {
    type: string
    sql: ${TABLE}."CLIENT_CONTRACTOR_RELATIONSHIP" ;;
  }

  dimension: comment {
    type: string
    sql: ${TABLE}."COMMENT" ;;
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

  dimension: full_name {
    type: string
    sql: ${TABLE}."FULL_NAME" ;;
  }

  dimension: governmentid_file_id {
    type: number
    sql: ${TABLE}."GOVERNMENTID_FILE_ID" ;;
  }

  dimension: incorporation_document_file_id {
    type: number
    sql: ${TABLE}."INCORPORATION_DOCUMENT_FILE_ID" ;;
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}."IS_ACTIVE" ;;
  }

  dimension: linkedin_url {
    type: string
    sql: ${TABLE}."LINKEDIN_URL" ;;
  }

  dimension: operation_type {
    type: string
    sql: ${TABLE}."OPERATION_TYPE" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: screening_id {
    type: number
    sql: ${TABLE}."SCREENING_ID" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: tinorein_file_id {
    type: number
    sql: ${TABLE}."TINOREIN_FILE_ID" ;;
  }

  dimension_group: updated {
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: website_url {
    type: string
    sql: ${TABLE}."WEBSITE_URL" ;;
  }

  measure: count {
    type: count
    drill_fields: [full_name]
  }
}
