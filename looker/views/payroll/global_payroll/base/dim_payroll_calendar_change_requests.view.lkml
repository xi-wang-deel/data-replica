view: dim_payroll_calendar_change_requests {
  label: "dim_payroll_calendar_change_requests"
  sql_table_name:
    -- if dev -- dev_analytics.payroll.dim_payroll_calendar_change_requests
    -- if prod -- analytics.payroll.dim_payroll_calendar_change_requests
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Isabel Rojas ;;
## Created date: 2025-07-01;;
## Updated date: 2025-07-01;;
## Description: This table contains the request submitted for changes on the payroll calendar of a certain client;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payroll_calendar_change_request_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.payroll_calendar_change_request_id ;;
    description: "PK of the table. ID of the request"
  }
  dimension: organization_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID"
  }
  dimension: legal_entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.legal_entity_id ;;
    description: "ID of the legal entity"
  }
  dimension: payroll_settings_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.payroll_settings_id ;;
    description: "ID of the payroll settings or payroll group"
  }
  dimension: requested_by_user_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.requested_by_user_id ;;
    description: "ID of the user that requested the change, could be internal or client"
  }
  dimension: request_review_status {
    type: string
    group_label: "Request Related Fields"
    sql: ${TABLE}.request_review_status ;;
    description: "Status of the request. This could be NOT_STARTED, IN_PROGRESS, COMPLETED, or CANCELED"
  }
  dimension: version {
    type: number
    group_label: "Request Related Fields"
    sql: ${TABLE}.version ;;
    description: "Stores the current version for the change request. It defaults to 1. If a client wants to make changes before a PRM has the chance to review it, the version will be version+1"
  }
  dimension: tax_year {
    type: number
    group_label: "Request Related Fields"
    sql: ${TABLE}.tax_year ;;
    description: "Tax year"
  }
  dimension: is_super_user {
    type: yesno
    group_label: "Request Related Fields"
    sql: ${TABLE}.is_super_user ;;
    description: "Boolean that indicates if it's a super user. Therefore doesn't need approval on the request"
  }
  dimension_group: created_at {
    type: time
    group_label: "Timestamps"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}.created_at AS TIMESTAMP_NTZ) ;;
    description: "Timestamp when the request was submitted"
  }
  dimension_group: updated_at {
    type: time
    group_label: "Timestamps"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}.updated_at AS TIMESTAMP_NTZ) ;;
    description: "Timestamp when the record was updated"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_total_requestes {
    label: "Count Total Requests Submitted"
    description: "Number of total requests submitted"
    type: count_distinct
    sql: ${payroll_calendar_change_request_id} ;;
  }

  measure: count_total_requestes_reviewed {
    label: "Count Total Requests Reviewed"
    description: "Number of total requests submitted that were reviewed"
    type: count_distinct
    sql: ${payroll_calendar_change_request_id} ;;
    filters: [request_review_status: "COMPLETED"]
  }

#}

}
