view: fact_time_tracking_timesheet_reports {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_hr.fact_time_tracking_timesheet_reports
   -- if prod -- analytics.deel_hr.fact_time_tracking_timesheet_reports
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'FLORIS_EEKEN' ;;
## Created date:09/04/25;;
## Updated date:09/04/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{


  dimension: unique_key {
    primary_key: yes
    hidden: yes
    label: "Unique Key"
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique primary key of the model consisting of organization_id, legal_entity_id, reporting_month."
  }

  dimension: legal_entity_id {
    label: "Legal Entity ID"
    type: number
    sql: ${TABLE}.legal_entity_id ;;
    description: "This is the legal entity id that the worker is doing the work for.
Always shows the client LE entity that the contract is associated with for all contract types."
  }

  dimension: organization_id {
    label: "Organization ID"
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Related id to the organization table. Unique identifier of an organization."
  }

  dimension_group: reporting_month {
    group_label: "Reporting Month"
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
    sql: ${TABLE}.reporting_month ;;
    description: "The reporting month, derived by truncating the event timestamp to the month level."
  }

  dimension: count_timesheet_summary_contracts {
    label: "Count Timesheet Summary Contracts"
    type: number
    sql: ${TABLE}.count_timesheet_summary_contracts ;;
    description: "The count of distinct contracts categorized as 'summary' and processed during the reporting month."
  }

  dimension: count_timesheet_late_approval_contracts {
    label: "Count Timesheet Late Approval Contracts"
    type: number
    sql: ${TABLE}.count_timesheet_late_approval_contracts ;;
    description: "The count of distinct contracts categorized as 'late_approval' and processed during the reporting month."
  }

  dimension: count_timesheet_on_call_contracts {
    label: "Count Timesheet on Call Contracts"
    type: number
    sql: ${TABLE}.count_timesheet_on_call_contracts ;;
    description: "The count of distinct contracts categorized as 'on_call' and processed during the reporting month."
  }

  dimension: count_timesheet_summary_records {
    label: "Count Timesheet Summary Records"
    type: number
    sql: ${TABLE}.count_timesheet_summary_records ;;
    description: "The sum of records categorized as 'summary' for the reporting month."
  }

  dimension: count_timesheet_late_approval_records {
    label: "Count Timesheet Late Approval Records"
    type: number
    sql: ${TABLE}.count_timesheet_late_approval_records ;;
    description: "The sum of records categorized as 'late_approval' for the reporting month."
  }

  dimension: count_timesheet_on_call_records {
    label: "Count Timesheet on Call Records"
    type: number
    sql: ${TABLE}.count_timesheet_on_call_records ;;
    description: "The sum of records categorized as 'on-call' for the reporting month."
  }

  dimension: count_timesheet_summary_prm_downloads {
    label: "Count Timesheet Summary Prm Downloads"
    type: number
    sql: ${TABLE}.count_timesheet_summary_prm_downloads ;;
    description: "The sum of 'summary' reports downloaded from the PRM portal during the reporting month."
  }

  dimension: count_timesheet_summary_admin_downloads {
    label: "Count Timesheet Summary Admin Downloads"
    type: number
    sql: ${TABLE}.count_timesheet_summary_admin_downloads ;;
    description: "The sum of 'summary' reports downloaded from the ADMIN portal during the reporting month."
  }

  dimension: count_timesheet_late_approval_prm_downloads {
    type: number
    sql: ${TABLE}.count_timesheet_late_approval_prm_downloads ;;
    description: "The sum of 'late_approval' reports downloaded from the PRM portal during the reporting month.  "
  }

  dimension: count_timesheet_late_approval_admin_downloads {
    type: number
    sql: ${TABLE}.count_timesheet_late_approval_admin_downloads ;;
    description: "The sum of 'late_approval' reports downloaded from the ADMIN portal during the reporting month."
  }

  dimension: count_timesheet_on_call_prm_downloads {
    type: number
    sql: ${TABLE}.count_timesheet_on_call_prm_downloads ;;
    description: "The sum of 'on_call' reports downloaded from the PRM portal during the reporting month.  "
  }

  dimension: count_timesheet_on_call_admin_downloads {
    type: number
    sql: ${TABLE}.count_timesheet_on_call_admin_downloads ;;
    description: "The sum of 'on_call' reports downloaded from the ADMIN portal during the reporting month."
  }

  dimension: count_timesheet_summary_failed_attempts {
    label: "Count Timesheet Summary Failed Attempts"
    type: number
    sql: ${TABLE}.count_timesheet_summary_failed_attempts ;;
    description: "The count of failed attempts for 'summary' records during the reporting month."
  }

  dimension: count_timesheet_summary_generation_attempts {
    type: number
    sql: ${TABLE}.count_timesheet_summary_generation_attempts ;;
    description: "The count of generation attempts for 'summary' records during the reporting month."
  }

  dimension: count_timesheet_late_approval_failed_attempts {
    label: "Count Timesheet Late Approval Failed Attempts"
    type: number
    sql: ${TABLE}.count_timesheet_late_approval_failed_attempts ;;
    description: "The count of failed attempts for 'late_approval' records during the reporting month."
  }

  dimension: count_timesheet_late_approval_generation_attempts {
    type: number
    sql: ${TABLE}.count_timesheet_late_approval_generation_attempts ;;
    description: "The count of generation attempts for 'late_approval' records during the reporting month."
  }

  dimension: count_timesheet_on_call_failed_attempts {
    label: "Count Timesheet on Call Failed Attempts"
    type: number
    sql: ${TABLE}.count_timesheet_on_call_failed_attempts ;;
    description: "The count of failed attempts for 'on_call' records during the reporting month."
  }

  dimension: count_timesheet_on_call_generation_attempts {
    type: number
    sql: ${TABLE}.count_timesheet_on_call_generation_attempts ;;
    description: "The count of generation attempts for 'on_call' records during the reporting month."
  }

  dimension: entity_arr_in_usd {
    label: "Entity Arr In USD"
    type: number
    sql: ${TABLE}.entity_arr_in_usd ;;
    description: "The total ARR (Annual Recurring Revenue) in USD for the legal entity during the reporting month."
  }

#}


##################
#---MEASURES---#
##################

#{

  measure: count {
    hidden: no
    type: count
  }


#}

}
