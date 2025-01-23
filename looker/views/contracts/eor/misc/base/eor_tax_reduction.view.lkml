view: eor_tax_reduction {
  sql_table_name:
   -- if dev -- dev_analytics.eor.eor_tax_reduction
   -- if prod -- analytics.eor.eor_tax_reduction
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:10/08/24;;
## Updated date:10/08/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: tax_reduction_id {
    type: string
    sql: ${TABLE}.tax_reduction_id ;;
    description: "Primary key for tax_reduction table"
  }

  dimension: tax_reduction_rule_id {
    type: string
    sql: ${TABLE}.tax_reduction_rule_id ;;
    description: "Foreign key to tax_reduction_rule table"
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}.eor_contract_id ;;
    description: "External key to deel EORContracts"
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}.invoice_id ;;
    description: "Foreign key to invoices table"
  }

  dimension: application_status {
    type: string
    sql: ${TABLE}.application_status ;;
    description: "Status of a tax reduction application"
  }

  dimension: client_confirmed_data {
    type: string
    sql: ${TABLE}.client_confirmed_data ;;
    description: "Information if client confirmed the tax reduction.

    Values:
    -YES
    -NO
    -YES_WITH_SALARY_CAP
    -YES_WITHOUT_SALARY_CAP"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "Country of the tax reduction rule"
  }

  dimension: has_client_confirmed {
    type: yesno
    sql: ${TABLE}.has_client_confirmed ;;
    description: "Flag indicating whether client confirmed tax reduction."
  }

  dimension: has_employee_confirmed {
    type: yesno
    sql: ${TABLE}.has_employee_confirmed ;;
    description: "Flag indicating whether employee confirmed tax reduction."
  }

  dimension_group: slack_sent_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter
    ]
    sql: ${TABLE}.slack_sent_at ;;
    description: "Timestamp when slack notification was sent"
  }

  dimension_group: email_sent_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter
    ]
    sql: ${TABLE}.email_sent_at ;;
    description: "Timestamp when email notification was sent"
  }

  dimension_group: employee_confirmed_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter
    ]
    sql: ${TABLE}.employee_confirmed_at ;;
    description: "Timestamp when employee confirmed tax reduction"
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter
    ]
    sql: ${TABLE}.created_at ;;
    description: "Timestamp when tax reduction record was created"
  }

  dimension_group: deleted_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter
    ]
    sql: ${TABLE}.deleted_at ;;
    description: "Timestamp when record was deleted"
  }

  dimension_group: application_status_updated_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter
    ]
    sql: ${TABLE}.application_status_updated_at ;;
    description: "Timestamp when application status was updated"
  }

  dimension_group: client_confirmed_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter
    ]
    sql: ${TABLE}.client_confirmed_at ;;
    description: "Timestamp when client confirmed tax reduction"
  }

  dimension_group: updated_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp when tax reduction record was last updated"
  }

  dimension_group: slack_in_progress_sent_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter
    ]
    sql: ${TABLE}.slack_in_progress_sent_at ;;
    description: "Timestamp when slack in progress notification was sent"
  }

  dimension: client_status {
    type: string
    sql: ${TABLE}.client_status ;;
    description: "What is the client status on tax reduction"
  }

  dimension: employee_status {
    type: string
    sql: ${TABLE}.employee_status ;;
    description: "What is the employee status on tax reduction"
  }

#}

}
