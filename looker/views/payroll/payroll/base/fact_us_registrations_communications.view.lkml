view: fact_us_registrations_communications {
    label: "fact_us_registrations_communications"
    sql_table_name:
     -- if dev -- dev_analytics.payroll.fact_us_registrations_communications
     -- if prod -- analytics.payroll.fact_us_registrations_communications
     ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Aleksndra Plentsova ;;
## Created date: 15/05/25;;
## Updated date: 12/05/25;;
## Description: View model with US registration related communications. Relevant for the PEO and USP entities ;;

#}

##################
#---DIMENSIONS---#
##################

  dimension: agency {
    type: string
    sql: ${TABLE}."AGENCY" ;;
  }
  dimension: communication_type {
    type: string
    sql: ${TABLE}."COMMUNICATION_TYPE" ;;
  }
  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: document_url {
    type: string
    sql: ${TABLE}."DOCUMENT_URL" ;;
  }
  dimension: middesk_communication_id {
    type: number
    sql: ${TABLE}."MIDDESK_COMMUNICATION_ID" ;;
  }
  dimension: middesk_communication_oid {
    type: string
    sql: ${TABLE}."MIDDESK_COMMUNICATION_OID" ;;
  }
  dimension: middesk_registration_oid {
    type: string
    sql: ${TABLE}."MIDDESK_REGISTRATION_OID" ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: state {
    type: string
    sql: ${TABLE}."STATE" ;;
  }
  dimension: subject {
    type: string
    sql: ${TABLE}."SUBJECT" ;;
  }
  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

##################
#----MEASURES----#
##################

  measure: count_communications {
    type: count_distinct
    sql:${TABLE}."MIDDESK_COMMUNICATION_OID"  ;;
  }
}
