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
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Unique primary key of the model consisting of organization_id, legal_entity_id, reporting_month."
  }

  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}.legal_entity_id ;;
    description: "This is the legal entity id that the worker is doing the work for.
Always shows the client LE entity that the contract is associated with for all contract types."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Related id to the organization table. Unique identifier of an organization."
  }

  dimension_group: reporting_month {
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

  dimension: count_timesheet_contracts {
    type: number
    sql: ${TABLE}.count_timesheet_contracts ;;
    description: "The count of distinct contracts associated with the timesheet records for the reporting month."
  }

  dimension: count_timesheet_payroll_cycles {
    type: number
    sql: ${TABLE}.count_timesheet_payroll_cycles ;;
    description: "The count of distinct payroll cycles associated with the timesheet records for the reporting month."
  }

  dimension: count_timesheet_summary_records {
    type: number
    sql: ${TABLE}.count_timesheet_summary_records ;;
    description: "The sum of records categorized as 'summary' for the reporting month."
  }

  dimension: count_timesheet_late_approval_records {
    type: number
    sql: ${TABLE}.count_timesheet_late_approval_records ;;
    description: "The sum of records categorized as 'late_approval' for the reporting month."
  }

  dimension: count_timesheet_on_call_records {
    type: number
    sql: ${TABLE}.count_timesheet_on_call_records ;;
    description: "The sum of records categorized as 'on-call' for the reporting month."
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
