view: deel_mobility_cases {
  sql_table_name:
   -- if dev -- dev_analytics.mobility.deel_mobility_cases
   -- if prod -- analytics.mobility.deel_mobility_cases
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:04/01/24;;
## Updated date:04/01/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: case_id {
    type: string
    sql: ${TABLE}.case_id ;;
    primary_key: yes
    link: {
      label: "Internal Website Link"
      url: "https://admin.deel.network/mobility/case-management/cases/{{ value }}"
    }
    description: "Unique ID for the record"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Contract id, external key to the deel contract.oid"
  }

  dimension: applicant_id {
    type: string
    sql: ${TABLE}.applicant_id ;;
    description: "Visa applicant id"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Unique ID for the organization that is requesting the case"
  }

  dimension: updated_by_id {
    type: string
    sql: ${TABLE}.updated_by_id ;;
    description: "Id of the user who last updated the case"
  }

  dimension: created_by_id {
    type: string
    sql: ${TABLE}.created_by_id ;;
    description: "Id of the user who created the case"
  }

  dimension: visa_type_id {
    type: string
    sql: ${TABLE}.updated_by_id ;;
    description: "Id of the visa type of the case"
  }

  dimension: draft_contract_oid {
    type: string
    sql: ${TABLE}.draft_contract_oid ;;
    description: "Id of the draft contract used for the standalone visa"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Current status of the case"
  }

  dimension: case_migration_status {
    type: string
    sql: ${TABLE}.case_migration_status ;;
    description: "Was the case created normally, through product migration or soft deleted"
  }

  dimension: origin {
    type: string
    sql: ${TABLE}.origin ;;
    description: "How the case was originated"
  }

  dimension: case_type_name {
    type: string
    sql: ${TABLE}.case_type_name ;;
    description: "Name of the case type"
  }

  dimension: visa_type {
    type: string
    sql: ${TABLE}.visa_type ;;
    description: "Type of visa the case relates to"
  }

  dimension: is_onboarding {
    type: yesno
    sql: ${TABLE}.is_onboarding ;;
    description: "If the case was created during onboarding"
  }

  dimension: closure_reason_type {
    type: string
    sql: ${TABLE}.closure_reason_type ;;
    description: "Reason for closing the case grouped by type"
  }

  dimension: closure_note {
    type: string
    sql: ${TABLE}.closure_note ;;
    description: "Detailed reason for closing the case"
  }

  dimension: has_new_case {
    type: yesno
    sql: ${TABLE}.has_new_case ;;
    description: "Was the case replaced by a new one at closure"
  }

  dimension: new_case_id {
    type: string
    sql: ${TABLE}.new_case_id ;;
    description: "Id of the new case created in replacement of current case"
  }

  dimension: new_case_type_name {
    type: string
    sql: ${TABLE}.new_case_type_name ;;
    description: "what type of case was created in replacement of this one"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "Alpha 2 code for the country for which the case is requested"
  }

  dimension: deel_region {
    type: string
    sql: ${TABLE}.deel_region ;;
    description: "Region the country is in, as defined by the RevOps team"
  }

  dimension: sub_region {
    type: string
    sql: ${TABLE}.sub_region ;;
    description: "Sub-region the country is in, as defined by the RevOps team"
  }

  dimension: expected_completion_date {
    type: date
    sql: ${TABLE}.expected_completion_date ;;
    description: "Date the case is expected to be completed at"
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "Timestamp for record creation"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp for record last updated time"
  }

  dimension_group: closed_at {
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
    sql: ${TABLE}.closed_at ;;
    description: "timestamp for record closure"
  }

  dimension: days_to_close {
    type: number
    sql: ${TABLE}.days_to_close ;;
    description: "how many days it took for our agents to close the case"
  }

  dimension: days_difference_to_expected_completion_date {
    type: number
    sql: ${TABLE}.days_difference_to_expected_completion_date ;;
    description: "Amount of days between processed date and expected completion date"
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
