view: i9_sections_2 {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_eor.i9_sections_2
    -- if prod -- analytics.dbt_eor.i9_sections_2
    ;;

  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: number
    sql: ${TABLE}."ID" ;;
  }
  dimension_group: approved {
    type: time
    timeframes: [raw, time, date, week, month, quarter]
    sql: CAST(${TABLE}."APPROVED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }
  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: documents_additional_info {
    type: string
    sql: ${TABLE}."DOCUMENTS_ADDITIONAL_INFO" ;;
  }
  dimension: employee_citizenship {
    type: string
    sql: ${TABLE}."EMPLOYEE_CITIZENSHIP" ;;
  }
  dimension: employee_first_name {
    type: string
    sql: ${TABLE}."EMPLOYEE_FIRST_NAME" ;;
  }
  dimension: employee_last_name {
    type: string
    sql: ${TABLE}."EMPLOYEE_LAST_NAME" ;;
  }
  dimension: employee_middle_name {
    type: string
    sql: ${TABLE}."EMPLOYEE_MIDDLE_NAME" ;;
  }
  dimension: i9_representative_invitation_id {
    type: number
    sql: ${TABLE}."I9_REPRESENTATIVE_INVITATION_ID" ;;
  }
  dimension_group: rejected {
    type: time
    timeframes: [raw, time, date, week, month, quarter]
    sql: CAST(${TABLE}."REJECTED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: rejection_reason {
    type: string
    sql: ${TABLE}."REJECTION_REASON" ;;
  }
  dimension: representative_business_address {
    type: string
    sql: ${TABLE}."REPRESENTATIVE_BUSINESS_ADDRESS" ;;
  }
  dimension: representative_business_name {
    type: string
    sql: ${TABLE}."REPRESENTATIVE_BUSINESS_NAME" ;;
  }
  dimension: representative_city {
    type: string
    sql: ${TABLE}."REPRESENTATIVE_CITY" ;;
  }
  dimension: representative_first_name {
    type: string
    sql: ${TABLE}."REPRESENTATIVE_FIRST_NAME" ;;
  }
  dimension: representative_last_name {
    type: string
    sql: ${TABLE}."REPRESENTATIVE_LAST_NAME" ;;
  }
  dimension: representative_state {
    type: string
    sql: ${TABLE}."REPRESENTATIVE_STATE" ;;
  }
  dimension: representative_title {
    type: string
    sql: ${TABLE}."REPRESENTATIVE_TITLE" ;;
  }
  dimension: representative_zip {
    type: string
    sql: ${TABLE}."REPRESENTATIVE_ZIP" ;;
  }
  dimension: status {
    type: string
    label: "I9 section 2 status"
    sql: ${TABLE}."STATUS" ;;
    html:
    {% if value == 'approved' %}
      <div style="color: black; background-color: #9CBA69; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% else %}
      <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% endif %} ;;
  }
  dimension: supporting_document_type {
    type: string
    sql: ${TABLE}."SUPPORTING_DOCUMENT_TYPE" ;;
  }
  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter]
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  # ----- Custom dimensions ------


  # ----- Measures ------

  measure: count {
    type: count
    drill_fields: [detail*]
  }


  # ----- Sets of fields for drilling ------
  set: detail {
    fields: [
  id,
  representative_last_name,
  representative_first_name,
  employee_last_name,
  employee_middle_name,
  employee_first_name,
  representative_business_name
  ]
  }

}
