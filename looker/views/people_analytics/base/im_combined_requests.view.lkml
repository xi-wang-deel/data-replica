view: im_combined_requests {
  sql_table_name: 
   -- if dev -- dev_people_analytics.information_mart.im_combined_requests
   -- if prod -- people_analytics.information_mart.im_combined_requests
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'LUCAS_MANZATTO' ;;
## Created date:07/08/25;;
## Updated date:07/08/25;;
## Description:'Table that combines the requests coming from the HCP and IPO sources';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: request_type {
    type: string
    sql: ${TABLE}.request_type ;;
    description: "The type of the request"
  }

  dimension: req_id {
    type: string
    sql: ${TABLE}.req_id ;;
    description: "The requisition ID."
  }

  dimension: worker_id {
    type: number
    sql: ${TABLE}.worker_id ;;
    description: "Worker ID of the Worker"
  }

  dimension: summary {
    type: string
    sql: ${TABLE}.summary ;;
    description: "Brief description of the ticket."
  }

  dimension: type_of_change_to_existing_approved_headcount {
    type: string
    sql: ${TABLE}.type_of_change_to_existing_approved_headcount ;;
    description: "Describes the nature of the headcount change request."
  }

  dimension: hiring_manager {
    type: string
    sql: ${TABLE}.hiring_manager ;;
    description: "Name of the hiring manager."
  }

  dimension: department_head {
    type: string
    sql: ${TABLE}.department_head ;;
    description: "The Head of the department"
  }

  dimension: key {
    type: string
    sql: ${TABLE}.key ;;
    description: "The key of the request"
  }

  dimension: finance_department {
    type: string
    sql: ${TABLE}.finance_department ;;
    description: "In what Finance Department the worker belongs to"
  }

  dimension: sales_product_line {
    type: string
    sql: ${TABLE}.sales_product_line ;;
    description: "The worker sales product line"
  }

  dimension: sales_sub_region {
    type: string
    sql: ${TABLE}.sales_sub_region ;;
    description: "The worker sales subregion"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Current status of the Jira ticket."
  }

  dimension: updated_month {
    type: string
    sql: ${TABLE}.updated_month ;;
    description: "Month when the ticket was last updated."
  }

  dimension: region {
    type: string
    sql: ${TABLE}.region ;;
    description: "Region linked to the request."
  }

  dimension: sales_region {
    type: string
    sql: ${TABLE}.sales_region ;;
    description: "The worker sales region"
  }

  dimension: team_member_full_name {
    type: string
    sql: ${TABLE}.team_member_full_name ;;
    description: "The worker's full name."
  }

  dimension: backfill_type {
    type: string
    sql: ${TABLE}.backfill_type ;;
    description: "Indicates the type of backfill, if applicable."
  }

  dimension_group: resolved_at {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.resolved_at ;;
    description: "Resolution timestamp of the ticket."
  }

  dimension: current_department {
    type: string
    sql: ${TABLE}.current_department ;;
    description: "Current department related to the ticket."
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Creation timestamp of the Jira ticket."
  }

  dimension: job_title {
    type: string
    sql: ${TABLE}.job_title ;;
    description: "Job Title"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "Country linked to the ticket or request."
  }

  dimension: sales_segment {
    type: string
    sql: ${TABLE}.sales_segment ;;
    description: "The worker sales segment"
  }

  dimension: number_of_headcount_requested {
    type: number
    sql: ${TABLE}.number_of_headcount_requested ;;
    description: "Total headcount requested in the ticket."
  }

  dimension: _row {
    type: number
    sql: ${TABLE}._row ;;
    description: "Row number from the source file."
  }

  dimension: market_tier {
    type: number
    sql: ${TABLE}.market_tier ;;
    description: "Market tier classification for the request."
  }

  dimension_group: _fivetran_synced {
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
    sql: ${TABLE}._fivetran_synced ;;
    description: "Timestamp when the record was last synced by Fivetran."
  }

  dimension: linked_issues {
    type: string
    sql: ${TABLE}.linked_issues ;;
    description: "List of Jira issues linked to this ticket."
  }

  dimension: reason_for_role {
    type: string
    sql: ${TABLE}.reason_for_role ;;
    description: "Justification for opening the role."
  }

  dimension: dept_clean {
    type: string
    sql: ${TABLE}.dept_clean ;;
    description: ""
  }

  dimension: manager_preferred_name {
    type: string
    sql: ${TABLE}.manager_preferred_name ;;
    description: "The preferred name of the worker's manager."
  }

  dimension: department_chain {
    type: string
    sql: ${TABLE}.department_chain ;;
    description: "The chain of departments of the worker"
  }

  dimension: chain_length {
    type: number
    sql: ${TABLE}.chain_length ;;
    description: "The amount of departments in the department chain"
  }

  dimension: department {
    type: string
    sql: ${TABLE}.department ;;
    description: "The worker department"
  }

  dimension: department_tier_2 {
    type: string
    sql: ${TABLE}.department_tier_2 ;;
    description: "The second department in the department route hierarchy"
  }

  dimension: department_tier_3 {
    type: string
    sql: ${TABLE}.department_tier_3 ;;
    description: "The third department in the department route hierarchy"
  }

  dimension: department_tier_4 {
    type: string
    sql: ${TABLE}.department_tier_4 ;;
    description: "The fourth department in the department route hierarchy"
  }

  dimension: days_to_resolution {
    type: number
    sql: ${TABLE}.days_to_resolution ;;
    description: "The amount of days passed between the creation and resolution of the request"
  }

#}

}
