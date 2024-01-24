view: gainsight_call_to_action {
  sql_table_name: dbt_success.gainsight_call_to_action ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'TREVOR_PAHIGIAN' ;;
## Created date:11/08/23;;
## Updated date:11/08/23;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      cta_id,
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

  dimension: creator_id {
    hidden: yes
    type: string
    sql: ${TABLE}.creator_id ;;
    description: "GS User ID of the user that created the CTA"
  }

  dimension: success_plan_id {
    hidden: yes
    type: string
    sql: ${TABLE}.success_plan_id ;;
    description: "GS success plan ID associated with the CTA"
  }

  dimension: reason_id {
    hidden: yes
    type: string
    sql: ${TABLE}.reason_id ;;
    description: "GS CTA Reason ID assigned to the CTA"
  }

  dimension: type_id {
    hidden: yes
    type: string
    sql: ${TABLE}.type_id ;;
    description: "GS CTA Type ID assigned to the CTA"
  }

  dimension: status_id {
    hidden: yes
    type: string
    sql: ${TABLE}.status_id ;;
    description: "GS CTA Status ID assigned to the CTA"
  }

  dimension: owner_id {
    hidden: yes
    type: string
    sql: ${TABLE}.owner_id ;;
    description: "GS User ID of user assigned as CTA owner"
  }

  dimension: priority_id {
    hidden: yes
    type: string
    sql: ${TABLE}.priority_id ;;
    description: "GS CTA Priority ID assigned to the CTA"
  }

  dimension: company_id {
    hidden: yes
    type: string
    sql: ${TABLE}.company_id ;;
    description: "GS Company ID associated to the CTA"
  }

  dimension: comments {
    group_label: "CTA Dimensions"
    type: string
    sql: ${TABLE}.comments ;;
    description: "Comments entered on the CTA object"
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
    sql: ${TABLE}.cta_gsid_url ;;
    link: {
      label: "Link to the CTA in Gainsight"
      url: "{{ value }}"
    }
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
    description: "Status of a CTA whether it is past the due date (True/False)"
  }

  dimension: is_closed {
    group_label: "CTA Booleans"
    type: yesno
    sql: ${TABLE}.is_closed ;;
    description: "It indicates whether a CTA is closed"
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

  dimension_group: _fivetran_synced {
    hidden: yes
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
    description: "Timestamp that the CTA record last synced with fivetran"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

  measure: count_overdue_ctas {
    label: "Count total overdue CTAs"
    type: count_distinct
    sql: ${cta_id} ;;
    filters: [is_overdue: "yes"]
    drill_fields: [detail*]
  }

#}

}
