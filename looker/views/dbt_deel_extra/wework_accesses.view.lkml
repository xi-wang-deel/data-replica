view: fact_wework_accesses {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_extra.dim_coworking_accesses
   -- if prod -- analytics.dbt_deel_extra.dim_coworking_accesses
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JONNY_DRODGE' ;;
## Created date:09/16/24;;
## Updated date:09/16/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: coworking_accesses_id {
    type: number
    sql: ${TABLE}.coworking_accesses_id ;;
    description: "Unique of a unique coworking subscription. This is the primary key of this table"
    primary_key: yes
    group_label: "IDs"
  }

  dimension: jira_ticket_id {
    type: number
    sql: ${TABLE}.jira_ticket_id ;;
    description: "Identifier of the jira ticket where this subscription was requested. Will
    always be null when it's a new subscription but will be filled once the subscription is
    active or was active in the past"
    group_label: "IDs"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Contract ID associated with the coworking subscription"
    group_label: "IDs"
  }

  dimension: public_id {
    type: string
    sql: ${TABLE}.public_id ;;
    description: "The public ID of the coworking subscription, represented as a UUID"
    group_label: "IDs"
  }

  dimension: coworking_id {
    type: number
    sql: ${TABLE}.coworking_id ;;
    description: "Identifier of the coworking where the subscription belongs"
    group_label: "IDs"
  }

  dimension: jira_ticket_key {
    type: string
    sql: ${TABLE}.jira_ticket_key ;;
    description: "Jira identifier key of the ticket related to the subscription"
    group_label: "Jira data"
  }

  dimension: vendor_type {
    type: string
    sql: ${TABLE}.vendor_type ;;
    description: "Vendor of where this subscription belongs. Wework is the primary vendor
    on the day this table was created, but it's possible to have more vendors in
    the future"
    group_label: "Coworking data"
  }

  dimension: jira_ticket_type {
    type: string
    sql: ${TABLE}.jira_ticket_type ;;
    description: "They can be Cancel, Invite or null when it's a new ticket"
    group_label: "Jira data"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Status of the subscription. It can be new, active or cancelled"
    group_label: "Coworking data"
  }

  dimension_group: created_at {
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
    description: "Timestamp of when a given subscription was created"
    group_label: "Coworking data"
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
    description: "Timestamp of the last update in a given subscription"
    group_label: "Coworking data"
  }

  dimension_group: cancelled_at {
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
    sql: ${TABLE}.cancelled_at ;;
    description: "Timestamp of when a given subscription was cancelled"
    group_label: "Coworking data"
  }

  dimension_group: activated_at {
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
    sql: ${TABLE}.activated_at ;;
    description: "Timestamp of when a given subscription was activated. Here activated means
    when the status of the subscription = ACTIVE"
    group_label: "Coworking data"
  }

  dimension: cancellation_scheduled_at {
    type: date
    sql: ${TABLE}.cancellation_scheduled_at ;;
    description: "Timestamp of when the status of a given subscription will become cancelled"
    group_label: "Coworking data"
  }

  measure: count_wework_passes {
    label: "Count WeWork IDs"
    type: count_distinct
    sql: ${TABLE}.coworking_accesses_id ;;
  }

  measure: count_distinct_contracts {
    type: count_distinct
    sql: ${TABLE}.contract_id;;
  }

#}

}
