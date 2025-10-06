view: gainsight_call_to_action {
  sql_table_name:
    -- if dev -- dev_analytics.customer_success.gainsight_call_to_action
    -- if prod -- analytics.customer_success.gainsight_call_to_action
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'TREVOR_PAHIGIAN' ;;
## Created date:02/08/24;;
## Updated date:02/08/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      cta_id,
      organization_id,
      sf_owner_id,
      cta_name,
      cta_status,
      cta_priority,
      cta_type,
      cta_reason,
      closed_date,
      due_date,
      is_closed,
      is_overdue,
      created_date,
      cta_url
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: cta_id {
    group_label: "CTA Dimensions"
    primary_key: yes
    type: string
    sql: ${TABLE}.cta_id ;;
    description: "The gainsight ID associated with the call_to_action (CTA)"
  }

  dimension: success_plan_id {
    group_label: "CTA FK"
    type: string
    sql: ${TABLE}.success_plan_id ;;
    description: "GS success plan ID associated with the CTA"
  }

  dimension: sf_owner_id {
    group_label: "CTA FK"
    type: string
    sql: ${TABLE}.sf_owner_id ;;
    description: "Identifier for a user (Deel employee) in Salesforce"
  }

  dimension: organization_id {
    group_label: "CTA FK"
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: ticket_id {
    group_label: "CTA Dimensions"
    type: string
    sql: ${TABLE}.ticket_id ;;
    description: "The ticket id related to the CTA record"
  }

  dimension: over_due_type {
    group_label: "CTA Dimensions"
    type: string
    sql: ${TABLE}.over_due_type ;;
    description: "Overdue/Due in Next 7 Days/Open (Due in more than 7 days)"
  }

  dimension: cta_name {
    group_label: "CTA Dimensions"
    type: string
    sql: ${TABLE}.cta_name ;;
    description: "Name of the CTA record"
  }

  dimension: escalation_rejection_reason {
    group_label: "CTA Dimensions"
    type: string
    sql: ${TABLE}.escalation_rejection_reason ;;
    description: "Reason for rejecting the escalation"
  }

  dimension: cta_reason {
    group_label: "CTA Dimensions"
    type: string
    sql: ${TABLE}.cta_reason ;;
    description: "Value selected for the CTA reason"
  }

  dimension: cta_type {
    group_label: "CTA Dimensions"
    type: string
    sql: ${TABLE}.cta_type ;;
    description: "Value selected for the CTA type"
  }

  dimension: cta_priority {
    group_label: "CTA Dimensions"
    type: string
    sql: ${TABLE}.cta_priority ;;
    description: "Value selected for the CTA priority"
  }

  dimension: cta_status {
    group_label: "CTA Dimensions"
    type: string
    sql: ${TABLE}.cta_status ;;
    description: "Value selected for the CTA status                  "
  }

  dimension: cta_url {
    group_label: "CTA Dimensions"
    type: string
    sql: ${TABLE}.cta_url ;;
    description: "Link to the CTA in Gainsight   "
  }

  dimension: days_past_due_date {
    group_label: "CTA Dimensions"
    type: number
    sql: ${TABLE}.days_past_due_date ;;
    description: "The number of days past the due date of a CTA"
  }

  dimension: age {
    group_label: "CTA Dimensions"
    type: number
    sql: ${TABLE}.age ;;
    description: "For how long a CTA is open (Closed Date - Created Date) or (Today - Created Date)"
  }

  dimension: is_overdue {
    group_label: "CTA Booleans"
    type: yesno
    sql: ${TABLE}.is_overdue ;;
    description: "Returns TRUE if the CTA was past its due date on the current day"
  }

  dimension: is_closed {
    group_label: "CTA Booleans"
    type: yesno
    sql: ${TABLE}.is_closed ;;
    description: "Returns TRUE if the CTA was closed on the current day or prior"
  }

  dimension: is_created {
    group_label: "CTA Booleans"
    type: yesno
    sql: ${TABLE}.is_created ;;
    description: "Returns TRUE if the CTA was created on the current day"
  }

  dimension: is_open {
    group_label: "CTA Booleans"
    type: yesno
    sql: ${TABLE}.is_open ;;
    description: "Returns TRUE if the CTA was not closed on the current day"
  }

  dimension: is_due {
    group_label: "CTA Booleans"
    type: yesno
    sql: ${TABLE}.is_due ;;
    description: "Returns TRUE if the CTA was due on the current day"
  }

  dimension: due_date {
    group_label: "CTA Dates"
    type: date
    sql: ${TABLE}.due_date ;;
    description: "Due date of a CTA"
  }

  dimension: original_due_date {
    group_label: "CTA Dates"
    type: date
    sql: ${TABLE}.original_due_date ;;
    description: "The original due date of a CTA"
  }

  dimension: closed_date {
    group_label: "CTA Dates"
    type: date
    sql: ${TABLE}.closed_date ;;
    description: "CTA Closed Date"
  }

  dimension_group: created {
    group_label: "CTA Dates"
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
    description: "Timestamp of creation for a CTA"
  }

  dimension: updated_at {
    group_label: "CTA Dates"
    type: date_time
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp that the CTA record was last updated"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    label: "Count Cta"
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
