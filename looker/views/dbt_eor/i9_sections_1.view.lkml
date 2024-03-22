view: i9_sections_1 {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_eor.i9_sections_1
    -- if prod -- analytics.dbt_eor.i9_sections_1
    ;;

  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: number
    sql: ${TABLE}."ID" ;;
  }
  dimension: additional_document_type {
    type: string
    sql: ${TABLE}."ADDITIONAL_DOCUMENT_TYPE" ;;
  }
  dimension: apartment {
    type: string
    sql: ${TABLE}."APARTMENT" ;;
  }
  dimension_group: approved {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."APPROVED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: arn_uscis_number {
    type: string
    sql: ${TABLE}."ARN_USCIS_NUMBER" ;;
  }
  dimension_group: authorized_to_work_until {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."AUTHORIZED_TO_WORK_UNTIL" AS TIMESTAMP_NTZ) ;;
  }
  dimension: city {
    type: string
    sql: ${TABLE}."CITY" ;;
  }
  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }
  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension_group: dob {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."DOB" ;;
  }
  dimension: email {
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }
  dimension: first_name {
    type: string
    sql: ${TABLE}."FIRST_NAME" ;;
  }
  dimension: i94_number {
    type: string
    sql: ${TABLE}."I94_NUMBER" ;;
  }
  dimension: last_name {
    type: string
    sql: ${TABLE}."LAST_NAME" ;;
  }
  dimension: legal_status {
    type: string
    sql: ${TABLE}."LEGAL_STATUS" ;;
  }
  dimension: middle_name {
    type: string
    sql: ${TABLE}."MIDDLE_NAME" ;;
  }
  dimension: other_last_name {
    type: string
    sql: ${TABLE}."OTHER_LAST_NAME" ;;
  }
  dimension: passport_issuing_country {
    type: string
    sql: ${TABLE}."PASSPORT_ISSUING_COUNTRY" ;;
  }
  dimension: passport_number {
    type: string
    sql: ${TABLE}."PASSPORT_NUMBER" ;;
  }
  dimension: phone {
    type: string
    sql: ${TABLE}."PHONE" ;;
  }
  dimension: preparer_or_translator {
    type: yesno
    sql: ${TABLE}."PREPARER_OR_TRANSLATOR" ;;
  }
  dimension: preparer_or_translator_address {
    type: string
    sql: ${TABLE}."PREPARER_OR_TRANSLATOR_ADDRESS" ;;
  }
  dimension: preparer_or_translator_city {
    type: string
    sql: ${TABLE}."PREPARER_OR_TRANSLATOR_CITY" ;;
  }
  dimension: preparer_or_translator_first_name {
    type: string
    sql: ${TABLE}."PREPARER_OR_TRANSLATOR_FIRST_NAME" ;;
  }
  dimension: preparer_or_translator_last_name {
    type: string
    sql: ${TABLE}."PREPARER_OR_TRANSLATOR_LAST_NAME" ;;
  }
  dimension: preparer_or_translator_state {
    type: string
    sql: ${TABLE}."PREPARER_OR_TRANSLATOR_STATE" ;;
  }
  dimension: preparer_or_translator_zip {
    type: string
    sql: ${TABLE}."PREPARER_OR_TRANSLATOR_ZIP" ;;
  }
  dimension_group: rejected {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."REJECTED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: rejection_reason {
    type: string
    sql: ${TABLE}."REJECTION_REASON" ;;
  }
  dimension: signature {
    type: string
    sql: ${TABLE}."SIGNATURE" ;;
  }
  dimension: state {
    type: string
    sql: ${TABLE}."STATE" ;;
  }
  dimension: status {
    type: string
    label: "I9 section 1 status"
    sql: ${TABLE}."STATUS" ;;
    html:
    {% if value == 'approved' %}
      <div style="color: black; background-color: #9CBA69; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% else %}
      <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% endif %} ;;
  }
  dimension: street {
    type: string
    sql: ${TABLE}."STREET" ;;
  }
  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: us_ssn {
    type: string
    sql: ${TABLE}."US_SSN" ;;
  }
  dimension: zip {
    type: zipcode
    sql: ${TABLE}."ZIP" ;;
  }
  measure: count {
    type: count
    drill_fields: [detail*]
  }

  # ----- Sets of fields for drilling ------
  set: detail {
    fields: [
  id,
  preparer_or_translator_first_name,
  last_name,
  middle_name,
  other_last_name,
  preparer_or_translator_last_name,
  first_name
  ]
  }

}
