view: rpt_payroll_okrs_time_to_value {
  label: "rpt_payroll_okrs_time_to_value"
  sql_table_name:
   -- if dev -- dev_analytics.rpt_payroll.rpt_payroll_okrs_time_to_value
   -- if prod -- analytics.rpt_payroll.rpt_payroll_okrs_time_to_value
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Isabel Rojas ;;
## Created date: 04/14/25;;
## Updated date: 04/14/25;;
## Description: 'This table provides interim reporting on the Entities Time to Value calculation for the Payroll Lifecycle Q2 OKRs';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payroll_legal_entity_id {
    group_label: "Entity Information"
    type: number
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
    description: "Table PK. It is the ID of the entity"
  }

  dimension: legal_entity_name {
    group_label: "Entity Information"
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_NAME" ;;
    description: "The name of entity"
  }

  dimension: entity_time_to_value {
    group_label: "Entity Information"
    type: number
    sql: ${TABLE}."ENTITY_TIME_TO_VALUE" ;;
    description: "Time between onboarding start and first invoice due date. Measures how quickly value is realized"
  }

  dimension_group: onboarding_start {
    group_label: "Entity Information"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ONBOARDING_START_DATE" ;;
    description: "The date that the success plan started"
  }

  dimension: invoice_id {
    group_label: "Invoice Information"
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
    description: "ID of the invoice"
  }

  dimension_group: invoice_created {
    group_label: "Invoice Information"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."INVOICE_CREATED_AT" ;;
    description: "Timestamp when the invoice record was created"
  }

  dimension_group: invoice_due {
    group_label: "Invoice Information"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."INVOICE_DUE_DATE" AS TIMESTAMP_NTZ) ;;
    description: "Timestamp when invoice is due"
  }

  dimension: invoice_admin_dash_link {
    group_label: "Invoice Information"
    type: string
    sql: ${TABLE}."INVOICE_ADMIN_DASH_LINK" ;;
    description: "Link to the invoice in Admin"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: avg_entity_time_to_value{
    type: average
    label: "Avg Time to Value"
    sql: ${TABLE}."ENTITY_TIME_TO_VALUE" ;;
    description: "The average time to value for entities"
  }

#}
}
