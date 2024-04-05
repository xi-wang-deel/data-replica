view: deel_mobility_visa_applications {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_mobility.deel_mobility_visa_applications
        -- if prod -- analytics.dbt_mobility.deel_mobility_visa_applications
    ;;

  dimension: unique_key {
    primary_key: yes
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  dimension: visa_application_id {
    type: string
    sql: ${TABLE}."VISA_APPLICATION_ID" ;;
    link: {
      label: "Internal Website Link"
      url: "https://admin.deel.network/mobility/visa-applications/{{ value }}"
    }
    label: "Visa Application ID"
  }


  dimension: applicant_id {
    type: string
    sql: ${TABLE}."APPLICANT_ID" ;;
  }

  dimension: contract_id {
    type: string
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension: eor_contract_id {
    type: string
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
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
    sql: ${TABLE}."CREATED_AT" ;;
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
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  dimension_group: visa_application_completion {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."VISA_APPLICATION_DECISION_DATE" ;;
    description: "The date the visa application reached a decision"
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: company_name {
    type: string
    sql: ${TABLE}."COMPANY_NAME" ;;
  }

  dimension: employment_country {
    type: string
    sql: ${TABLE}."EMPLOYMENT_COUNTRY" ;;
  }

  dimension: hours_to_process_visa_application {
    type: number
    sql: ${TABLE}."HOURS_TO_PROCESS_VISA_APPLICATION" ;;
    description: "Number of hours from visa created date to visa completed date"
  }

  dimension: hours_to_first_response {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_TO_FIRST_RESPONSE" ;;
  }

  dimension: hours_in_application_preparation {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_APPLICATION_PREPARATION" ;;
  }

  dimension: hours_in_backlog {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_BACKLOG" ;;
  }

  dimension: hours_in_done {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_DONE" ;;
  }

  dimension: hours_in_awaiting_applicant {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_AWAITING_APPLICANT" ;;
  }

  dimension: hours_in_with_authorities {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_WITH_AUTHORITIES" ;;
  }

  dimension: hours_in_document_review {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_DOCUMENT_REVIEW" ;;
  }

  dimension: hours_in_local_procedures {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_LOCAL_PROCEDURES" ;;
  }

  dimension: hours_in_cancelled {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}."HOURS_IN_CANCELLED" ;;
  }


############### MEASURES ####################

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: count_completed {
    type: count
    filters: [status: "DONE, CANCELLED"]
    drill_fields: [detail*]
    description: "Number of Visa Applications marked as done or cancelled"
  }

  measure: avg_hours_to_process_visa_application {
    type: average
    sql: ${hours_to_process_visa_application} ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_to_first_response {
    type: average
    value_format_name: decimal_2
    sql: ${hours_to_first_response} ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_in_backlog{
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_backlog} ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_in_application_preparation{
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_application_preparation} ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_in_done{
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_done} ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_in_awaiting_applicant{
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_awaiting_applicant} ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_in_with_authorities{
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_with_authorities} ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_in_document_review{
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_document_review} ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_in_local_procedures{
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_local_procedures} ;;
    drill_fields: [detail*]
  }

  measure: avg_hours_in_cancelled{
    type: average
    value_format_name: decimal_2
    sql: ${hours_in_cancelled} ;;
    drill_fields: [detail*]
  }

  ############### SETS ####################
  set: detail {
    fields: [visa_application_id, company_name, status, deel_mobility_visa_applicants.first_name, deel_mobility_visa_applicants.last_name, created_date, hours_to_process_visa_application]
  }
}
