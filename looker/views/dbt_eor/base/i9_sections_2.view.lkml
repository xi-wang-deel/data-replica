view: i9_sections_2 {
  sql_table_name:
    -- if dev -- dev_analytics.eor.i9_sections_2
    -- if prod -- analytics.eor.i9_sections_2
    ;;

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
      representative_last_name,
      representative_first_name,
      employee_last_name,
      employee_middle_name,
      employee_first_name,
      representative_business_name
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

  dimension: i9_representative_invitation_id {
    type: number
    sql: ${TABLE}.i9_representative_invitation_id ;;
    description: "Invitation ID of a I9 representative."
  }

  dimension: reviewer_id {
    type: number
    sql: ${TABLE}.reviewer_id ;;
    description: "Unique Identifier of the user who reviewed the document. Links to the user_id."
  }

  dimension: representative_zip {
    group_label: "Representative Details"
    type: string
    sql: ${TABLE}.representative_zip ;;
    description: "ZIP code of a representative."
  }

  dimension: employee_last_name {
    group_label: "Employee Details"
    type: string
    sql: ${TABLE}.employee_last_name ;;
    description: "Last name of an employee."
  }

  dimension: employee_middle_name {
    group_label: "Employee Details"
    type: string
    sql: ${TABLE}.employee_middle_name ;;
    description: "Middle name of an employee (first letter)"
  }

  dimension: representative_title {
    group_label: "Representative Details"
    type: string
    sql: ${TABLE}.representative_title ;;
    description: "Title of a representative."
  }

  dimension: representative_first_name {
    group_label: "Representative Details"
    type: string
    sql: ${TABLE}.representative_first_name ;;
    description: "First name of a representative."
  }

  dimension: employee_citizenship {
    group_label: "Employee Details"
    type: string
    sql: ${TABLE}.employee_citizenship ;;
    description: "Citizenship of an employee."
  }

  dimension: representative_city {
    group_label: "Representative Details"
    type: string
    sql: ${TABLE}.representative_city ;;
    description: "City of a representative."
  }

  dimension: supporting_document_type {
    type: string
    sql: ${TABLE}.supporting_document_type ;;
    description: "Supporting document type."
  }

  dimension: representative_business_name {
    group_label: "Representative Details"
    type: string
    sql: ${TABLE}.representative_business_name ;;
    description: "Business name of a representative."
  }

  dimension: representative_last_name {
    group_label: "Representative Details"
    type: string
    sql: ${TABLE}.representative_last_name ;;
    description: "Last name of a representative."
  }

  dimension: representative_business_address {
    group_label: "Representative Details"
    type: string
    sql: ${TABLE}.representative_business_address ;;
    description: "Business address of a representative."
  }

  dimension: rejection_reason {
    type: string
    sql: ${TABLE}.rejection_reason ;;
    description: "I9 section 2 rejection reason."
  }

  dimension: rejection_reason_type {
    type: string
    sql: ${TABLE}.rejection_reason_type ;;
    description: "I9 section 2 rejection reason grouped."
  }

  dimension: document_name {
    type: string
    sql: ${TABLE}.document_name ;;
    description: "Document name"
  }

  dimension: documents_additional_info {
    type: string
    sql: ${TABLE}.documents_additional_info ;;
    description: "Documents additional info."
  }

  dimension: representative_state {
    group_label: "Representative Details"
    type: string
    sql: ${TABLE}.representative_state ;;
    description: "State of a representative."
  }

  dimension: employee_first_name {
    group_label: "Employee Details"
    type: string
    sql: ${TABLE}.employee_first_name ;;
    description: "First name of an employee"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "I9 section 2 status"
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
    sql: cast(${TABLE}.rejected_at as timestamp_ntz);;
    description: "Timestamp when I9 section 2 was rejected."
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
    description: "Timestamp when I9 section 2 was created."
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
    description: "Timestamp when I9 section 2 was updated."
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
    description: "Timestamp when I9 section 2 was approved."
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
