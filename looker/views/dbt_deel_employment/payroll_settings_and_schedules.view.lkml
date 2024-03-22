view: payroll_settings_and_schedules {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payroll.payroll_settings_and_schedules
    -- if prod -- analytics.dbt_payroll.payroll_settings_and_schedules
    ;;

## Owner: Maciej Szturo
## Created date: 2023-09-12
## Description: This view stores information about current payroll settings and schedules for EOR, GP and PEO contract types.


##################
#---PARAMETERS---#
##################

############
#---SETS---#
############

##################
#---DIMENSIONS---#
##################

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CREATED_AT" ;;
    description: "Timestamp when payroll setting record was created."
  }
  dimension: cycle_type {
    type: string
    sql: ${TABLE}."CYCLE_TYPE" ;;
    description: "Type of payment cycle (monthly, bimonthly, biweekly)."
  }
  dimension: experience_type {
    type: string
    sql: ${TABLE}."EXPERIENCE_TYPE" ;;
    description: "Type of contract (i.e. EOR, GP, PEO)."
  }
  dimension: has_embedded_payroll_enabled {
    type: yesno
    sql: ${TABLE}."HAS_EMBEDDED_PAYROLL_ENABLED" ;;
    description: "Flag (T/F) informing if entity has embedded payroll enabled."
  }
  dimension: icp_id {
    type: number
    sql: ${TABLE}."ICP_ID" ;;
    description: "Foreign key - ID of an ICP (in country partner)."
  }
  dimension: is_payroll_entity_setting_active {
    type: yesno
    sql: ${TABLE}."IS_PAYROLL_ENTITY_SETTING_ACTIVE" ;;
    description: "Flag (T/F) informing if given payroll setting is currently active."
  }
  dimension: lock_days_in_month {
    type: string
    sql: ${TABLE}."LOCK_DAYS_IN_MONTH" ;;
    description: "List containing lock days within a month. For cycle types other than monthly, there will be more than one item."
  }
  dimension: pay_days_in_month {
    type: string
    sql: ${TABLE}."PAY_DAYS_IN_MONTH" ;;
    description: "List containing pay days within a month. For cycle types other than monthly, there will be more than one item."
  }
  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
    description: "Foreign key - ID of a legal entity responsible for payroll."
  }
  dimension: payroll_settings_id {
    type: string
    primary_key: yes
    sql: ${TABLE}."PAYROLL_SETTINGS_ID" ;;
    description: "Primary key - unique ID of payroll setting record."
  }
  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."UPDATED_AT" ;;
    description: "Timestamp when payroll setting record was updated."
  }

#########################
#---CUSTOM DIMENSIONS---#
#########################

  dimension: is_20th_cutoff {
    type: yesno
    sql: iff(${lock_days_in_month} ilike '%20%', true, false) ;;
    description: "Flag (T/F) informing if entity has 20th cutoff date enabled - both for monthly and bimonthly cycles."
  }

#################
#--- MEASURES ---#
#################

############################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
############################################

}
