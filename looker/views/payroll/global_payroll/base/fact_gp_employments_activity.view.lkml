view: fact_gp_employments_activity {
  sql_table_name:
    -- if dev -- dev_analytics.payroll.fact_gp_employments_activity
    -- if prod -- analytics.payroll.fact_gp_employments_activity
    ;;

##################
#---PARAMETERS---#
##################

############
#---SETS---#
############

##################
#---DIMENSIONS---#
##################

  dimension: unique_key {
    group_label: "ID"
    hidden: yes
    description: "PK. It is a random string"
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  dimension_group: activity_date {
    group_label: "Date Fields"
    description: "Time period selected to identify active gp contracts"
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ACTIVITY_DATE" ;;
  }

  dimension_group: start_effective_date {
    group_label: "Date Fields"
    description: "Effective start date of the GP contract"
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."START_EFFECTIVE_DATE" ;;
  }

  dimension: contract_oid {
    group_label: "ID"
    description: "OID of GP contracts"
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension: payroll_organization_id {
    group_label: "ID"
    description: "It is the organization of payroll entity running the payroll cycle"
    type: string
    sql: ${TABLE}.payroll_organization_id ;;
  }

  dimension: employment_id {
    group_label: "ID"
    description: "Employment ID of GP employee"
    type: string
    sql: ${TABLE}."EMPLOYMENT_ID" ;;
  }

  dimension: gp_contract_id {
    group_label: "ID"
    description: "GP contract ID"
    type: number
    sql: ${TABLE}."GP_CONTRACT_ID" ;;
  }

  dimension: payroll_legal_entity_id {
    group_label: "ID"
    description: "Entity ID"
    type: number
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
  }

  dimension: contractor_profile_id {
    group_label: "ID"
    description: "FK ID for profile models. It is the ID of the GP contractor in profile models"
    type: number
    sql: ${TABLE}."CONTRACTOR_PROFILE_ID" ;;
  }

  dimension: payroll_event_id {
    group_label: "ID"
    description: "FK ID to payroll event tables."
    type: number
    sql: ${TABLE}."PAYROLL_EVENT_ID" ;;
  }

  dimension: is_parallel_payroll {
    group_label: "Activity information"
    description: "TRUE if the payroll cycle is PARALLEL"
    type: yesno
    sql: ${TABLE}."IS_PARALLEL_PAYROLL" ;;
  }

  dimension: monthly_contract_status {
    group_label: "Activity information"
    description: "Custom contract status for GP employee"
    type: string
    sql: ${TABLE}."MONTHLY_CONTRACT_STATUS" ;;
  }


#########################
#---CUSTOM DIMENSIONS---#
#########################

  dimension: is_active_today {
    group_label: "Activity information"
    description: "TRUE if the contract is active on the current day"
    type: yesno
    sql: iff(${activity_date_date} = current_date(), true, false) ;;
  }

#################
#--- MEASURES ---#
#################

  measure: count {
    description: "Total count records. See the specific counts to query total count of contracts, entities or organization"
    type: count
    drill_fields: []
  }

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

}
