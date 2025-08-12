view: im_time_off {
  sql_table_name: 
   -- if dev -- dev_people_analytics.information_mart.im_time_off
   -- if prod -- people_analytics.information_mart.im_time_off
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'LUCAS_MANZATTO' ;;
## Created date:08/05/25;;
## Updated date:08/05/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: ""
  }

  dimension: time_off_id {
    type: number
    sql: ${TABLE}.time_off_id ;;
    description: "Related id for time off requests"
  }

  dimension: time_off_approval_id {
    type: number
    sql: ${TABLE}.time_off_approval_id ;;
    description: "Primary key for approvals"
  }

  dimension: requestor_worker_id {
    type: number
    sql: ${TABLE}.requestor_worker_id ;;
    description: "The worker ID from the requestor"
  }

  dimension: recipient_worker_id {
    type: number
    sql: ${TABLE}.recipient_worker_id ;;
    description: "The worker ID from the recipient"
  }

  dimension: reviewer_worker_id {
    type: number
    sql: ${TABLE}.reviewer_worker_id ;;
    description: "The worker ID from the requestor"
  }

  dimension: preferred_name {
    type: string
    sql: ${TABLE}.preferred_name ;;
    description: "The worker's full name."
  }

  dimension: manager_preferred_name {
    type: string
    sql: ${TABLE}.manager_preferred_name ;;
    description: "The preferred name of the worker's manager."
  }

  dimension: department_top_level {
    type: string
    sql: ${TABLE}.department_top_level ;;
    description: "The top level department in the department hierarchy. Some examples are: R&D, S&M, G&A"
  }

  dimension: department {
    type: string
    sql: ${TABLE}.department ;;
    description: "The worker department"
  }

  dimension: finance_department {
    type: string
    sql: ${TABLE}.finance_department ;;
    description: "In what Finance Department the worker belongs to"
  }

  dimension: contract_type_main {
    type: string
    sql: ${TABLE}.contract_type_main ;;
    description: "Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO
6. CMOD"
  }

  dimension: worker_status {
    type: string
    sql: ${TABLE}.worker_status ;;
    description: "Employment hiring status of the worker. Possible statuses include: 

draft - Quote is still a draft
quote_requires_changes - Quote requires changes regarding worker details, contract details, etc.
pending_invite - Pending an invitation to be sent to the worker
invited - Invitation to join Deel has been sent to the worker
onboarding - Worker is currently onboarding (e.g. pending signatures or document submissions)
onboarding_at_risk - Worker onboarding is at risk, i.e. close to deadlines
onboarding_overdue - Worker onboarding steps (e.g. signatures, documents) are overdue
onboarded - Worker is fully-onboarded
active - Worker is active i.e. working
offboarding - Worker is offboarding
inactive - Worker is no longer active"
  }

    dimension_group: worker_start_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.worker_start_date ;;
    description: "Start date of the worker. May differ from the Contract Start date if the worker has changed contracts in the past."
  }

  dimension: termination_end_date {
    type: date
    sql: ${TABLE}.termination_end_date ;;
    description: "Final date when the contract termination was effective"
  }

  dimension: reviewer_preferred_name {
    type: string
    sql: ${TABLE}.reviewer_preferred_name ;;
    description: "The worker's full name."
  }

  dimension: time_off_type {
    type: string
    sql: ${TABLE}.time_off_type ;;
    description: "The type of time off being requested (e.g., vacation, sick leave, personal day)."
  }

  dimension: time_off_category {
    type: string
    sql: ${TABLE}.time_off_category ;;
    description: "The category of the time off. It groups the various time off types into specific categories, like Holiday or Vacation/Personal"
  }

  dimension: tracking_cadence {
    type: string
    sql: ${TABLE}.tracking_cadence ;;
    description: "The cadence that a unit of time off is tracked. For example, a fixed day."
  }

  dimension: pto_status {
    type: string
    sql: ${TABLE}.pto_status ;;
    description: "The current status of the time off request (e.g., pending, approved, denied)."
  }

  dimension: approval_status {
    type: string
    sql: ${TABLE}.approval_status ;;
    description: "Status field for approval"
  }

  dimension: amount {
    type: number
    sql: ${TABLE}.amount ;;
    description: "The amount of time off requested, typically in days or hours."
  }

  dimension: is_pto_request_this_week {
    type: yesno
    sql: ${TABLE}.is_pto_request_this_week ;;
    description: "Boolean indicating if there is a PTO request for the current week."
  }

  dimension: is_pto_request_this_month {
    type: yesno
    sql: ${TABLE}.is_pto_request_this_month ;;
    description: "Boolean indicating if there is a PTO request for the current month."
  }

  dimension: is_pto_request_this_quarter {
    type: yesno
    sql: ${TABLE}.is_pto_request_this_quarter ;;
    description: "Boolean indicating if there is a PTO request for the current quarter."
  }

  dimension: is_pto_request_this_year {
    type: yesno
    sql: ${TABLE}.is_pto_request_this_year ;;
    description: "Boolean indicating if there is a PTO request for the current year."
  }

  dimension: has_future_pto {
    type: yesno
    sql: ${TABLE}.has_future_pto ;;
    description: "Boolean indicating if worker has future approved PTO"
  }

  dimension: days_since_last_pto {
    type: number
    sql: ${TABLE}.days_since_last_pto ;;
    description: "How many days passed after the worker's last PTO. If the worker has started the PTO and it did not end yet, this will have value 0"
  }

  dimension: is_on_pto {
    type: yesno
    sql: ${TABLE}.is_on_pto ;;
    description: "Boolean indicating if the worker is on leave"
  }

  dimension: is_self_requested {
    type: yesno
    sql: ${TABLE}.is_self_requested ;;
    description: "Boolean indicating if the requestor and recipient are the sme."
  }

  dimension: is_reviewer_manager {
    type: yesno
    sql: ${TABLE}.is_reviewer_manager ;;
    description: "Boolean indicating if the worker reviewing the request is a manager"
  }

  dimension: is_recipient_reviewer {
    type: yesno
    sql: ${TABLE}.is_recipient_reviewer ;;
    description: "Boolean indicating if the worker set as reviewer is the same as the worker who is the recipient of the PTO. Due to migration issues, some information about the approvers was lost, and then the recipient was set as their own reviewer."
  }

  dimension: is_last_approval {
    type: yesno
    sql: ${TABLE}.is_last_approval ;;
    description: ""
  }

  dimension_group: pto_start_date {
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
    sql: ${TABLE}.pto_start_date ;;
    description: "The start date of the requested time off period."
  }

  dimension_group: pto_end_date {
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
    sql: ${TABLE}.pto_end_date ;;
    description: "The end date of the requested time off period."
  }

  dimension: requested_at {
    type: date
    sql: ${TABLE}.requested_at ;;
    description: "The timestamp when the time off request was submitted."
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
    description: "Date record was last updated"
  }

  dimension_group: last_updated_at {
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
    sql: ${TABLE}.last_updated_at ;;
    description: ""
  }

#}

}
