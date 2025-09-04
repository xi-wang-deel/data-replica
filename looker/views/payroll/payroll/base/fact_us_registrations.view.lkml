view: fact_us_registrations {
  label: "fact_us_registrations"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_us_registrations
   -- if prod -- analytics.payroll.fact_us_registrations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Aleksndra Plentsova ;;
## Created date: 15/05/25;;
## Updated date: 12/05/25;;
## Description: View model with US registration data. Relevant for the PEO and USP entities ;;

#}

##################
#---DIMENSIONS---#
##################

  dimension: agency {
    type: string
    sql: ${TABLE}."AGENCY" ;;
  }
  dimension: agency_key {
    type: string
    sql: ${TABLE}."AGENCY_KEY" ;;
  }
  dimension: agency_label {
    type: string
    sql: ${TABLE}."AGENCY_LABEL" ;;
  }
  dimension: agency_state {
    type: string
    sql: ${TABLE}."AGENCY_STATE" ;;
  }
  dimension: agency_status {
    type: string
    sql: ${TABLE}."AGENCY_STATUS" ;;
  }
  dimension_group: agency_updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."AGENCY_UPDATED_AT" ;;
  }
  dimension: agency_value {
    type: string
    sql: ${TABLE}."AGENCY_VALUE" ;;
  }
  dimension: city {
    type: string
    sql: ${TABLE}."CITY" ;;
  }
  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: deel_profile_id {
    type: number
    sql: ${TABLE}."DEEL_PROFILE_ID" ;;
  }
  dimension: is_peo {
    type: yesno
    sql: ${TABLE}."IS_PEO" ;;
  }
  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}."LEGAL_ENTITY_ID" ;;
  }
  dimension: middesk_registration_id {
    type: number
    sql: ${TABLE}."MIDDESK_REGISTRATION_ID" ;;
  }
  dimension: middesk_registration_oid {
    type: string
    sql: ${TABLE}."MIDDESK_REGISTRATION_OID" ;;
  }
  dimension: middesk_registration_state {
    type: string
    sql: ${TABLE}."MIDDESK_REGISTRATION_STATE" ;;
  }
  dimension: middesk_registration_status {
    type: string
    sql: ${TABLE}."MIDDESK_REGISTRATION_STATUS" ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension: registration_url {
    type: string
    sql: ${TABLE}."REGISTRATION_URL" ;;
  }
  dimension: unique_key {
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }
  dimension_group: updated_at {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }
  dimension: wants_foreign_reg {
    type: yesno
    sql: ${TABLE}."WANTS_FOREIGN_REG" ;;
  }
  dimension: wants_local_reg {
    type: yesno
    sql: ${TABLE}."WANTS_LOCAL_REG" ;;
  }
  dimension: wants_sui {
    type: yesno
    sql: ${TABLE}."WANTS_SUI" ;;
  }
  dimension: wants_swh {
    type: yesno
    sql: ${TABLE}."WANTS_SWH" ;;
  }
  dimension: jira_issue_key {
    type: string
    sql: ${TABLE}.jira_issue_key ;;
  }
  dimension: jira_issue_id {
    type: string
    sql: ${TABLE}.jira_issue_id ;;
  }
  dimension: has_jira_ticket_open {
    type: yesno
    sql: ${TABLE}.has_jira_ticket_open ;;
  }


##################
#----MEASURES----#
##################

  measure: count_registrations {
    type: count_distinct
    sql:${TABLE}."MIDDESK_REGISTRATION_OID"  ;;
  }
}
