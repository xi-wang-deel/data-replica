access_grant: can_access_pii_data {
  user_attribute: can_access_pii_data
  allowed_values: [ "yes" ]
}

view: payroll_qa_flags {
  label: "Payroll QA Flags"
  sql_table_name:
    -- if dev -- dev_analytics.payroll.payroll_qa_flags
    -- if prod -- analytics.payroll.payroll_qa_flags
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Joao Ducatti ;;
## Created date: 2023-10-18;;
## Updated date: 2024-04-11;;
## Description: 'Data for Payroll QA flags and flag changelog;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      payroll_event_id,
      contract_oid,
      country,
      flag_type,
      qa_type,
      target,
      last_change_log_message,
      last_change_log_message_created_at_time
    ]
  }

  parameter: date_granularity {
    type: unquoted
    default_value: "date"
    allowed_value: {
      label: "Date"
      value: "date"
    }
    allowed_value: {
      label: "Week"
      value: "week"
    }
    allowed_value: {
      label: "Month"
      value: "month"
    }
    allowed_value: {
      label: "Year"
      value: "year"
    }
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: flag_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.flag_id ;;
    description: "The table PK. Identify the flag"
  }

  dimension: public_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.public_id ;;
    description: "TBD"
  }

  dimension: legal_entity_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.legal_entity_id ;;
    description: "The entity of the contract"
  }

  dimension: payroll_event_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_event_id ;;
    description: "The payroll event of the contract"
  }

  dimension: runs_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.runs_id ;;
    description: "TBD"
  }

  dimension: eor_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.eor_id ;;
    description: "EOR ID of the contract"
  }

  dimension: icp_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.icp_id ;;
    description: "ICP ID of the contract"
  }

  dimension: contract_oid {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.contract_oid ;;
    description: "ID of the contract"
  }

  dimension: country {
    type: string
    group_label: "Flag Information"
    sql: ${TABLE}.country ;;
    description: "Country of the contract"
  }

  dimension: flag_description {
    type: string
    group_label: "Flag Information"
    sql: ${TABLE}.flag_description ;;
    description: "The description of the created QA flag"
  }

  dimension: contract_type {
    type: string
    group_label: "Flag Information"
    sql: ${TABLE}.contract_type ;;
    description: "The type of contract"
  }

  dimension: flag_type {
    type: string
    group_label: "Flag Information"
    sql: ${TABLE}.flag_type ;;
    description: "Type of the flag"
  }

  dimension: qa_type {
    type: string
    group_label: "Flag Information"
    sql: ${TABLE}.qa_type ;;
    description: "TBD"
  }

  dimension: employee_name {
    required_access_grants: [can_access_pii_data]
    type: string
    group_label: "Flag Information"
    sql: ${TABLE}.employee_name ;;
    description: "The name of employee for the contract"
  }

  dimension: target {
    type: string
    group_label: "Flag Information"
    sql: ${TABLE}.target ;;
    description: "The target team for the QA"
  }

  dimension: aggregator_alias {
    type: string
    group_label: "Flag Information"
    sql: ${TABLE}.aggregator_alias ;;
    description: "TBD"
  }

  dimension: legal_entity_name {
    type: string
    group_label: "Flag Information"
    sql: ${TABLE}.legal_entity_name ;;
    description: "The entity name of contract"
  }

  dimension: flag_status {
    type: string
    group_label: "Flag Information"
    sql: ${TABLE}.flag_status ;;
    description: "The status of the QA flag. Could be PENDING, SOLVED or OVERRULED"
  }

  dimension: last_change_log_message {
    type: string
    group_label: "Flag Status Change"
    sql: ${TABLE}.last_change_log_message ;;
    description: "Message of the last flag status change "
  }

  dimension: change_log_message_list {
    type: string
    group_label: "Flag Status Change"
    sql: ${TABLE}.change_log_message_list ;;
    description: "List of all messages from all flag status changes, from the first to the last flag change"
  }

  dimension: change_log_message_created_at_list {
    type: string
    group_label: "Flag Status Change"
    sql: ${TABLE}.change_log_message_created_at_list ;;
    description: "List of the message creation date of all flag status changes, from the first to the last flag change"
  }

  dimension: last_user_id {
    type: string
    group_label: "Flag Status Change"
    sql: ${TABLE}.last_user_id ;;
    description: "User ID who changed the flag for the last time"
  }

  dimension: last_user_name {
    type: string
    group_label: "Flag Status Change"
    sql: ${TABLE}.last_user_name ;;
    description: "User name who changed the flag for the last time"
  }

  dimension: change_log_user_name_list {
    type: string
    group_label: "Flag Status Change"
    sql: ${TABLE}.change_log_user_name_list ;;
    description: "List of the user names that changed the flag"
  }


  dimension_group: lock_date {
    type: time
    timeframes: [date, week, month, quarter, year]
    group_label: "Date Fields"
    sql: ${TABLE}.lock_date ;;
    description: "TBD"
  }

  dimension_group: created_at {
    type: time
    group_label: "Date Fields"
    datatype: datetime
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.calendar_date ;;
    description: "The date when the flag was created"
  }

  dimension_group: updated_at {
    type: time
    group_label: "Date Fields"
    datatype: datetime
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
    description: "The last time the flag was updated"
  }

  dimension_group: deleted_at {
    type: time
    group_label: "Date Fields"
    datatype: datetime
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.deleted_at ;;
    description: "The date on which the flag was deleted, if any"
  }

  dimension_group: last_change_log_message_created_at {
    type: time
    group_label: "Date Fields"
    datatype: datetime
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_change_log_message_created_at ;;
    description: "Date of creation of the message for the last change to the flag status"
  }

  dimension: dynamic_created_at {
    type: string
    label: "Dynamic Created At"
    group_label: "Dynamic Dimension"
    label_from_parameter: date_granularity
    sql:
      {% if date_granularity._parameter_value == "date" %} ${created_at_date}
      {% elsif date_granularity._parameter_value == "week" %} ${created_at_week}
      {% elsif date_granularity._parameter_value == "month" %} ${created_at_month}
      {% elsif date_granularity._parameter_value == "year" %} ${created_at_year}
      {% else %} ${created_at_date}
      {% endif %};;
  }


  dimension: count_daily_active_gp_contracts {
    hidden: yes
    type: number
    description: "The total number of daily active GP contracts"
    label: "Daily Active Contracts"
    sql: ${TABLE}.count_daily_active_gp_contracts ;;
  }

  dimension: count_weekly_active_gp_contracts {
    hidden: yes
    type: number
    description: "The total number of weekly active GP contracts"
    label: "Weekly Active Contracts"
    sql: ${TABLE}.count_weekly_active_gp_contracts  ;;
  }

  dimension: count_monthly_active_gp_contracts {
    hidden: yes
    type: number
    description: "The total number of monthly active GP contracts"
    label: "Monthly Active Contracts"
    sql: ${TABLE}.count_monthly_active_gp_contracts  ;;
  }

  dimension: count_daily_active_eor_contracts {
    hidden: yes
    type: number
    description: "The total number of daily active EOR contracts excluding internal contracts"
    label: "Daily Active Contracts"
    sql: ${TABLE}.count_daily_active_eor_contracts ;;
  }

  dimension: count_weekly_active_eor_contracts {
    hidden: yes
    type: number
    description: "The total number of weekly active EOR contracts excluding internal contracts"
    label: "Weekly Active Contracts"
    sql: ${TABLE}.count_weekly_active_eor_contracts  ;;
  }

  dimension: count_monthly_active_eor_contracts {
    hidden: yes
    type: number
    description: "The total number of monthly active EOR contracts excluding internal contracts"
    label: "Monthly Active Contracts"
    sql: ${TABLE}.count_monthly_active_eor_contracts  ;;
  }

  dimension: count_daily_active_gp_contracts_by_country {
    hidden: yes
    type: number
    description: "The total number of daily active GP contracts"
    label: "Daily Active Contracts by Country"
    sql: ${TABLE}.count_daily_active_gp_contracts_by_country ;;
  }

  dimension: count_weekly_active_gp_contracts_by_country {
    hidden: yes
    type: number
    description: "The total number of weekly active GP contracts"
    label: "Weekly Active Contracts by Country"
    sql: ${TABLE}.count_weekly_active_gp_contracts_by_country  ;;
  }

  dimension: count_monthly_active_gp_contracts_by_country {
    hidden: yes
    type: number
    description: "The total number of monthly active GP contracts"
    label: "Monthly Active Contracts by Country"
    sql: ${TABLE}.count_monthly_active_gp_contracts_by_country  ;;
  }

  dimension: count_daily_active_eor_contracts_by_country {
    hidden: yes
    type: number
    description: "The total number of daily active EOR contracts excluding internal contracts"
    label: "Daily Active Contracts by Country"
    sql: ${TABLE}.count_daily_active_eor_contracts_by_country ;;
  }

  dimension: count_weekly_active_eor_contracts_by_country {
    hidden: yes
    type: number
    description: "The total number of weekly active EOR contracts excluding internal contracts"
    label: "Weekly Active Contracts by Country"
    sql: ${TABLE}.count_weekly_active_eor_contracts_by_country  ;;
  }

  dimension: count_monthly_active_eor_contracts_by_country {
    hidden: yes
    type: number
    description: "The total number of monthly active EOR contracts excluding internal contracts"
    label: "Monthly Active Contracts by Country"
    sql: ${TABLE}.count_monthly_active_eor_contracts_by_country  ;;
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_flag {
    hidden: no
    type: count_distinct
    sql: ${flag_id} ;;
    description: "Count of distinct flags"
    drill_fields: [detail*]
  }

#}

}
