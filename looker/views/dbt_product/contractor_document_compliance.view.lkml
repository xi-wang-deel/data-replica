view: contractor_document_compliance {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.contractor_document_compliance
    -- if prod -- analytics.dbt_product.contractor_document_compliance
    ;;

  dimension_group: contractor_created {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."CONTRACTOR_CREATED_AT" ;;
  }

  dimension: contractor_profile_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."CONTRACTOR_PROFILE_ID" ;;
    link: {
      label: "Admin Profile"
      url: "https://admin.deel.network/users/{{ value }}"
    }
  }

  dimension: count_documents_uploaded {
    type: number
    sql: ${TABLE}."COUNT_DOCUMENTS_UPLOADED" ;;
  }

  dimension: count_requirements {
    type: number
    sql: ${TABLE}."COUNT_REQUIREMENTS" ;;
  }

  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }

  dimension_group: first_withdrawal_paid {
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
    sql: ${TABLE}."FIRST_WITHDRAWAL_PAID_AT" ;;
  }

  dimension: has_required_docs {
    type: yesno
    sql: ${TABLE}."HAS_REQUIRED_DOCS" ;;
  }

  dimension: has_met_requirements {
    type: yesno
    sql: ${TABLE}."HAS_MET_REQUIREMENTS" ;;
  }

  dimension: has_met_requirements_before_first_withdrawal {
    type: yesno
    sql: ${TABLE}."HAS_MET_REQUIREMENTS_BEFORE_FIRST_WITHDRAWAL" ;;
  }

  dimension: has_met_requirements_before_onboarding_completed {
    type: yesno
    sql: ${TABLE}."HAS_MET_REQUIREMENTS_BEFORE_ONBOARDING_COMPLETED" ;;
  }

  dimension_group: last_file_approved {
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
    sql: CAST(${TABLE}."LAST_FILE_APPROVED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: last_file_uploaded {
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
    sql: CAST(${TABLE}."LAST_FILE_UPLOADED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: onboarding_completed_datetime {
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
    sql: CAST(${TABLE}."ONBOARDING_COMPLETED_DATETIME" AS TIMESTAMP_NTZ) ;;
  }


############## MEASURES ############################

  measure: count {
    type: count
    drill_fields: [contractor_document_drill*]
  }

  measure: count_complete_by_first_withdrawal {
    type: count
    filters: [has_met_requirements_before_first_withdrawal: "TRUE"]
    drill_fields: [contractor_document_drill*]
  }

  measure: count_incomplete_by_first_withdrawal {
    type: count
    filters: [has_met_requirements_before_first_withdrawal: "FALSE"]
    drill_fields: [contractor_document_drill*]
  }

  ############## SETS ############################
  set: contractor_document_drill {
    fields: [contractor_profile_id, contractor_created_date, country, count_requirements, count_documents_uploaded]
  }
}
