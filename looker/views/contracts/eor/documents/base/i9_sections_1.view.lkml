view: i9_sections_1 {
  sql_table_name:
    -- if dev -- dev_analytics.eor.i9_sections_1
    -- if prod -- analytics.eor.i9_sections_1
    ;;

  drill_fields: [id]


##################
#---VIEW ADMIN---#
##################

#{

#}

##################
#------SETS------#
##################

#{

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

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: id {
    type: number
    primary_key: yes
    sql: ${TABLE}.id ;;
    description: "Primary key for table"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Contract ID - foreign key to contracts table where contract type = 'employee'."
  }

  dimension: reviewer_id {
    type: number
    sql: ${TABLE}.reviewer_id ;;
    description: "Unique Identifier of the user who reviewed the document. Links to the user_id."
  }

  dimension: arn_uscis_number {
    type: string
    sql: ${TABLE}.arn_uscis_number ;;
    description: "Alien Registration Number - USCIS"
  }

  dimension: preparer_or_translator_zip {
    group_label: "Preparer or Translator Details"
    type: string
    sql: ${TABLE}.preparer_or_translator_zip ;;
    description: "ZIP of a preparer or a translator."
  }

  dimension: city {
    group_label: "Employee Details"
    type: string
    sql: ${TABLE}.city ;;
    description: "City name."
  }

  dimension: us_ssn {
    type: string
    sql: ${TABLE}.us_ssn ;;
    description: "Social security number (US)."
  }

  dimension: signature {
    group_label: "Employee Details"
    type: string
    sql: ${TABLE}.signature ;;
    description: "Signature of an employee."
  }

  dimension: i94_number {
    type: string
    sql: ${TABLE}.i94_number ;;
    description: "I94 number (US)."
  }

  dimension: additional_document_type {
    type: string
    sql: ${TABLE}.additional_document_type ;;
    description: "Additional document type."
  }

  dimension: preparer_or_translator_address {
    group_label: "Preparer or Translator Details"
    type: string
    sql: ${TABLE}.preparer_or_translator_address ;;
    description: "Address c"
  }

  dimension: preparer_or_translator_city {
    group_label: "Preparer or Translator Details"
    type: string
    sql: ${TABLE}.preparer_or_translator_city ;;
    description: "City of a preparer or a translator."
  }

  dimension: street {
    group_label: "Employee Details"
    type: string
    sql: ${TABLE}.street ;;
    description: "Street of an employee."
  }

  dimension: rejection_reason {
    type: string
    sql: ${TABLE}.rejection_reason ;;
    description: "I9 section 1 rejection reason."
  }

  dimension: rejection_reason_type {
    type: string
    sql: ${TABLE}.rejection_reason_type ;;
    description: "I9 section 1 rejection reason grouped."
  }

  dimension: state {
    group_label: "Employee Details"
    type: string
    sql: ${TABLE}.state ;;
    description: "State of an employee."
  }

  dimension: legal_status {
    group_label: "Employee Details"
    type: string
    sql: ${TABLE}.legal_status ;;
    description: "Legal status of an employee."
  }

  dimension: first_name {
    group_label: "Employee Details"
    type: string
    sql: ${TABLE}.first_name ;;
    description: "First name of an employee."
  }

  dimension: email {
    group_label: "Employee Details"
    type: string
    sql: ${TABLE}.email ;;
    description: "Email of an employee."
  }

  dimension: zip {
    group_label: "Employee Details"
    type: string
    sql: ${TABLE}.zip ;;
    description: "ZIP code of an employee."
  }

  dimension: last_name {
    group_label: "Employee Details"
    type: string
    sql: ${TABLE}.last_name ;;
    description: "Last name of an employee."
  }

  dimension: middle_name {
    group_label: "Employee Details"
    type: string
    sql: ${TABLE}.middle_name ;;
    description: "Middle name (first letter) of an employee."
  }

  dimension: other_last_name {
    group_label: "Employee Details"
    type: string
    sql: ${TABLE}.other_last_name ;;
    description: "Other last name of an employee."
  }

  dimension: preparer_or_translator_first_name {
    group_label: "Preparer or Translator Details"
    type: string
    sql: ${TABLE}.preparer_or_translator_first_name ;;
    description: "First name of a preparer or a translator."
  }

  dimension: preparer_or_translator_state {
    group_label: "Preparer or Translator Details"
    type: string
    sql: ${TABLE}.preparer_or_translator_state ;;
    description: "State of a preparer or a translator."
  }

  dimension: phone {
    group_label: "Employee Details"
    type: string
    sql: ${TABLE}.phone ;;
    description: "Phone number of an employee."
  }

  dimension: preparer_or_translator_last_name {
    group_label: "Preparer or Translator Details"
    type: string
    sql: ${TABLE}.preparer_or_translator_last_name ;;
    description: "Last name of a preparer or a translator."
  }

  dimension: passport_number {
    group_label: "Employee Details"
    type: string
    sql: ${TABLE}.passport_number ;;
    description: "Passport number of an employee."
  }

  dimension: passport_issuing_country {
    group_label: "Employee Details"
    type: string
    sql: ${TABLE}.passport_issuing_country ;;
    description: "Passport issuing country of an employee."
  }

  dimension: apartment {
    group_label: "Employee Details"
    type: string
    sql: ${TABLE}.apartment ;;
    description: "Apartment number of an employee."
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Status of a I9 section 1."
    html:
    {% if value == 'approved' %}
    <div style="color: black; background-color: #9CBA69; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% else %}
    <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% endif %} ;;
  }

  dimension: reviewer_name {
    group_label: "Reviewer Details"
    type: string
    sql: ${TABLE}.reviewer_name ;;
    description: "Name of the user who reviewed the document. This is linked by the user_id of the reviewer."
  }

  dimension: reviewer_username {
    group_label: "Reviewer Details"
    type: string
    sql: ${TABLE}.reviewer_username ;;
    description: "Username of the user who reviewed the document. This is linked by the user_id of the reviewer."
  }

  dimension: preparer_or_translator {
    group_label: "Preparer or Translator Details"
    type: yesno
    sql: ${TABLE}.preparer_or_translator ;;
    description: "Is preparer or translator? (T/F)"
  }

  dimension_group: dob {
    group_label: "Employee Details"
    type: time
    sql: ${TABLE}.dob ;;
    description: "Date of birth of an employee."
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
  }

  dimension_group: contract_created {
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
    sql: cast(${TABLE}.contract_created_at as timestamp_ntz);;
    description: "Timestamp when the linked contract was created"
  }

  dimension_group: contract_activated {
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
    sql: cast(${TABLE}.contract_activated_at as timestamp_ntz);;
    description: "Timestamp when the linked contract was activated"
  }

  dimension_group: contract_start {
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
    sql: cast(${TABLE}.contract_start_date as timestamp_ntz);;
    description: "Timestamp when the linked contract was activated"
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
    sql: cast(${TABLE}.created_at as timestamp_ntz);;
    description: "Timestamp when I9 section 1 was created."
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
    sql: cast(${TABLE}.updated_at as timestamp_ntz) ;;
    description: "Timestamp when I9 section 1 was updated."
  }

  dimension_group: approved {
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
    sql: cast(${TABLE}.approved_at as timestamp_ntz) ;;
    description: "Timestamp when I9 section 1 was approved."
  }

  dimension_group: rejected {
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
    sql: cast(${TABLE}.rejected_at as timestamp_ntz) ;;
    description: "Timestamp when I9 section 1 was rejected."
  }

  dimension_group: authorized_to_work_until {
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
    sql: cast(${TABLE}.authorized_to_work_until as timestamp_ntz);;
    description: "Timestamp indicating date till when employee is authorised to work."
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
