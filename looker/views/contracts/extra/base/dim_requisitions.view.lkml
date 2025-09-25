view: dim_requisitions {
  sql_table_name:
   -- if dev -- dev_analytics.extras.dim_requisitions
   -- if prod -- analytics.extras.dim_requisitions
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:08/23/24;;
## Updated date:04/21/25;;
## Description:'This view contains requisitions data for the VMS product';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: requisition_id {
    primary_key: yes
    group_label: "IDs"
    type: number
    sql: ${TABLE}.requisition_id ;;
    description: "PK of the table"
  }

  dimension: public_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.public_id ;;
    description: "System public id"
  }

  dimension: organization_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Reference to the Organization entity"
  }

  dimension: approval_policy_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.approval_policy_id ;;
    description: "Reference to the ApprovalPolicies entity"
  }

  dimension: created_by_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.created_by_id ;;
    description: "Reference to the Profile entity"
  }

  dimension: updated_by_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.updated_by_id ;;
    description: "Reference to the Profile entity"
  }

  dimension: title {
    group_label: "Requisition data"
    type: string
    sql: ${TABLE}.title ;;
    description: "Requisition title"
  }

  dimension: requisition_status {
    group_label: "Requisition data"
    type: string
    sql: ${TABLE}.requisition_status ;;
    description: "Requisition status"
  }

  dimension: contract_length_type {
    group_label: "Requisition data"
    type: string
    sql: ${TABLE}.contract_length_type ;;
    description: "Length of contract"
  }

  dimension: employment_type {
    group_label: "Requisition data"
    type: string
    sql: ${TABLE}.employment_type ;;
    description: "Employment type"
  }

  dimension: currency {
    group_label: "Requisition data"
    type: string
    sql: ${TABLE}.currency ;;
    description: "Rate currency of requisition salary range"
  }

  dimension: rate_scale {
    group_label: "Requisition data"
    type: string
    sql: ${TABLE}.rate_scale ;;
    description: "Rate scale of requisition salary range"
  }

  dimension: work_mode {
    group_label: "Requisition data"
    type: string
    sql: ${TABLE}.work_mode ;;
    description: "Requisition work mode"
  }

  dimension: job_description {
    group_label: "Requisition data"
    type: string
    sql: ${TABLE}.job_description ;;
    description: "Job description"
  }

  dimension: contract_type {
    group_label: "Requisition data"
    type: string
    sql: ${TABLE}.contract_type ;;
    description: "List of possible contract types"
  }

  dimension: close_reason {
    group_label: "Requisition data"
    type: string
    sql: ${TABLE}.close_reason ;;
    description: "Close reason for requisition"
  }

  dimension: close_note {
    group_label: "Requisition data"
    type: string
    sql: ${TABLE}.close_note ;;
    description: "Free text close note for requisitio"
  }

  dimension: locations {
    group_label: "Requisition data"
    type: string
    sql: ${TABLE}.locations ;;
    description: "List of locations position open at"
  }

  dimension: service_status {
    group_label: "Requisition data"
    type: string
    sql: ${TABLE}.service_status ;;
    description: "Service status of requisition"
  }

  dimension: count_of_candidates {
    group_label: "Candidate data"
    type: number
    sql: ${TABLE}.count_of_candidates ;;
    description: "Total number of candidates per requisition."
  }

  dimension: count_of_candidates_with_contract {
    group_label: "Candidate data"
    type: number
    sql: ${TABLE}.count_of_candidates_with_contract ;;
    description: "Number of candidates with a contract per requisition"
  }

  dimension: count_of_candidates_pending_approval {
    group_label: "Candidate data"
    type: number
    sql: ${TABLE}.count_of_candidates_pending_approval ;;
    description: "Number of candidates that are in pending approval status per requisition"
  }

  dimension: active_assigned_partners {
    group_label: "Requisition data"
    type: string
    sql: ${TABLE}.active_assigned_partners ;;
    description: "Names of the active talent partners assigned"
  }

  dimension: quantity {
    group_label: "Requisition data"
    type: number
    sql: ${TABLE}.quantity ;;
    description: "Requisition position quantity"
  }

  dimension: has_automatching_request {
    group_label: "Requisition data"
    type: yesno
    sql: ${TABLE}.has_automatching_request ;;
    description: "True if the given requistion has at least 1 automatching request for a vendor. Not all requests returns a result (a potential match)"
  }

  dimension: has_automatching_result {
    group_label: "Requisition data"
    type: yesno
    sql: ${TABLE}.has_automatching_result ;;
    description: "True if the given requistion has at least 1 automatching request that returned a result for a potential matching vendor"
  }

  dimension: has_any_candidate {
    group_label: "Requisition data"
    type: yesno
    sql: ${TABLE}.has_any_candidate ;;
    description: "Returns true if this requisition has one or more candidates associated with it."
  }

  dimension: has_sales_touchpoint {
    group_label: "Requisition data"
    type: yesno
    sql: ${TABLE}.has_sales_touchpoint ;;
    description: "True if an organization has a SF opportunity with Deel Talent as a product line item."
  }

  dimension: has_comments {
    group_label: "Comment data"
    type: yesno
    sql: ${TABLE}.has_comments ;;
    description: "True if the requisition has any comments"
  }

    dimension: has_comments_both_parties {
    group_label: "Comment data"
    type: yesno
    sql: ${TABLE}.has_comments_both_parties ;;
    description: "True if the requisition has comments from both the client and the talent partner."
  }

  dimension: yoe_min {
    group_label: "Requisition data"
    type: number
    sql: ${TABLE}.yoe_min ;;
    description: "Minimum year of experience for position"
  }

  dimension: count_of_accepted_automatching_suggestions {
    group_label: "Requisition data"
    type: number
    sql: ${TABLE}.count_of_accepted_automatching_suggestions ;;
    description: "Number of accepted auto matching vendors for the given requisition"
  }
  dimension: hours_per_month {
    group_label: "Requisition data"
    type: number
    sql: ${TABLE}.hours_per_month ;;
    description: "Hours per month if part-time contract"
  }

  dimension: rate_max {
    group_label: "Requisition data"
    type: string
    sql: ${TABLE}.rate_max ;;
    description: "Max rate of requisition salary range"
  }

  dimension: job_family {
    group_label: "Requisition data"
    type: string
    sql: ${TABLE}.job_family ;;
    description: "Job family of the requisition"
  }


  dimension: industry {
    group_label: "Requisition data"
    type: string
    sql: ${TABLE}.industry ;;
    description: "Industry of the requisition"
  }


  dimension: rate_min {
    group_label: "Requisition data"
    type: string
    sql: ${TABLE}.rate_min ;;
    description: "Min rate of requisition salary range"
  }

  dimension_group: start_date {
    group_label: "Requisition dates"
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
    sql: ${TABLE}.start_date ;;
    description: "Timestamp when contract will start"
  }

  dimension_group: end_date {
    group_label: "Requisition dates"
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
    sql: ${TABLE}.end_date ;;
    description: "Timestamp when contract potentially will end"
  }

  dimension_group: status_updated_at {
    group_label: "Requisition dates"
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
    sql: ${TABLE}.status_updated_at ;;
    description: "Date when status was updated"
  }

  dimension_group: created_at {
    group_label: "Requisition dates"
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
    description: "Creation date of the requisition"
  }

  dimension_group: updated_at {
    group_label: "Requisition dates"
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
    description: "Timestamp of update of the record"
  }

  dimension_group: activated_at {
    group_label: "Requisition dates"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.activated_at ;;
    description: "Timestamp when requisition is live, as in shared with at least 1 vendor."
  }

  dimension_group: deactivated_at {
    group_label: "Requisition dates"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.deactivated_at ;;
    description: "Timestamp when no vendor can submit the given requistion (reaches status closed)."
  }

#}

}
