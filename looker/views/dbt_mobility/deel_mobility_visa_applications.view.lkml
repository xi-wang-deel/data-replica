view: deel_mobility_visa_applications {
  sql_table_name: "DBT_MOBILITY"."DEEL_MOBILITY_VISA_APPLICATIONS"
    ;;
  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: string
    sql: ${TABLE}."ID" ;;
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

############### MEASURES ####################

  measure: count {
    type: count
    drill_fields: [visa_application_drill*]
  }

  measure: avg_hours_to_process_visa_application {
    type: average
    sql: ${hours_to_process_visa_application} ;;
    drill_fields: [visa_application_drill*]
  }

  ############### SETS ####################
  set: visa_application_drill {
    fields: [id, company_name, status, deel_mobility_visa_applicants.first_name, deel_mobility_visa_applicants.last_name, created_date, hours_to_process_visa_application]
  }
}
