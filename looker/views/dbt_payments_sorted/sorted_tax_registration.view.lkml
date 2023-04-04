view: sorted_tax_registration {
  sql_table_name: "DBT_SORTED_PUBLIC"."SORTED_TAX_REGISTRATION"
    ;;

  dimension_group: approval_receive {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."APPROVAL_RECEIVE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: business_id {
    type: string
    sql: ${TABLE}."BUSINESS_ID" ;;
  }

  dimension: confirmation_document_id {
    type: string
    sql: ${TABLE}."CONFIRMATION_DOCUMENT_ID" ;;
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

  dimension: data {
    type: string
    sql: ${TABLE}."DATA" ;;
  }

  dimension: is_correction {
    type: yesno
    sql: ${TABLE}."IS_CORRECTION" ;;
  }

  dimension: pages_validity {
    type: string
    sql: ${TABLE}."PAGES_VALIDITY" ;;
  }

  dimension_group: reported {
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
    sql: CAST(${TABLE}."REPORTED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: sent_with_sorted {
    type: yesno
    sql: ${TABLE}."SENT_WITH_SORTED" ;;
  }

  dimension: started_submission_process {
    type: yesno
    sql: ${TABLE}."STARTED_SUBMISSION_PROCESS" ;;
  }

  dimension: tax_registration_country {
    type: string
    sql: ${TABLE}."TAX_REGISTRATION_COUNTRY" ;;
  }

  dimension: tax_registration_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."TAX_REGISTRATION_ID" ;;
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

  measure: count_distinct_tax_registration_forms {
    type: count
    drill_fields: [tax_registration_id, business_id, tax_registration_country, created_raw, reported_raw]
  }
}
