view: dim_eor_contract_copyright_tax_relief_documents {
  sql_table_name:
   -- if dev -- dev_analytics.eor.dim_eor_contract_copyright_tax_relief_documents
   -- if prod -- analytics.eor.dim_eor_contract_copyright_tax_relief_documents
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:08/05/25;;
## Updated date:08/05/25;;
## Description:'Table containing monthly eligibility check-in forms for tax relief documents in Poland';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: eor_contract_copyright_tax_relief_document_id {
    type: string
    sql: ${TABLE}.eor_contract_copyright_tax_relief_document_id ;;
    description: "Primary Key"
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}.eor_contract_id ;;
    description: "EOR Contract ID"
  }

  dimension: eor_contract_copyright_tax_relief_id {
    type: string
    sql: ${TABLE}.eor_contract_copyright_tax_relief_id ;;
    description: "Join key on eor_contract_copyright_tax_reliefs"
  }

  dimension: form_builder_submission_id {
    type: string
    sql: ${TABLE}.form_builder_submission_id ;;
    description: "ID of form builder form submission"
  }

  dimension: rejection_reason {
    type: string
    sql: ${TABLE}.rejection_reason ;;
    description: "Reason provided when a document is rejected"
  }

  dimension: submission_year_month {
    type: string
    sql: ${TABLE}.submission_year_month ;;
    description: "Used for monthly filtering of documents (e.g., “2025_06”)"
  }

  dimension: submission_status {
    type: string
    sql: ${TABLE}.submission_status ;;
    description: "The current status of the monthly report sent by employee"
  }

  dimension: tax_percentage {
    type: number
    sql: ${TABLE}.tax_percentage ;;
    description: "Tax percentage of CTR on the moment that this monthly document was created"
  }

  dimension_group: submitted_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.submitted_at ;;
    description: "The date that document was submitted by employee"
  }

  dimension_group: updated_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp when record was updated"
  }

  dimension_group: submission_deadline_date {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.submission_deadline_date ;;
    description: "The deadline date to employee submit the report"
  }

  dimension_group: reviewed_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reviewed_at ;;
    description: "Timestamp when document was reviewed by HRX"
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Timestamp when record was created"
  }

#}

}
