view: outreach_calls {
  sql_table_name:
   -- if dev -- dev_analytics.sales.outreach_calls
   -- if prod -- analytics.sales.outreach_calls
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MIGUEL_CHAMBEL' ;;
## Created date:11/27/24;;
## Updated date:11/27/24;;
## Description: Source of truth for Outreach calls. Can be used to measure activities and compare against Salesforce Activities;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: outreach_call_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.outreach_call_id ;;
    description: "Call id from outreach"
    link: {
      label: "Outreach Call link"
      url: "https://web.outreach.io/calls/{{ value }}/edit"
    }
  }

  dimension: call_state {
    group_label: "Call Details"
    type: string
    sql: ${TABLE}.call_state ;;
    description: "no_answer, canceled, completed, failed etc"
  }

  dimension: call_notes {
    group_label: "Call Details"
    type: string
    sql: ${TABLE}.call_notes ;;
    description: "Any written notes aboout the call"
  }

  dimension: call_direction {
    group_label: "Call Details"
    type: string
    sql: ${TABLE}.call_direction ;;
    description: "Inbound or Outbound"
  }

  dimension_group: call_dialed {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.call_dialed_at ;;
    description: "Time stamp of when the call was dialed"
  }

  dimension_group: call_answered {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.call_answered_at ;;
    description: "Time stamp of when the call was answered"
  }

  dimension_group: call_completed {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.call_completed_at ;;
    description: "Time stamp of when the call was completed"
  }

  dimension_group: call_created {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.call_created_at ;;
    description: "Time stamp of when the call record was created"
  }

  dimension: salesforce_user_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.salesforce_user_id ;;
    description: "Salesforce User ID in outreach"
    link: {
      label: "Salesforce link"
      url: "https://deel.lightning.force.com/lightning/{{ value }}"
    }
  }

  dimension: salesforce_account_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.salesforce_account_id ;;
    description: "Salesforce Account ID in outreach"
    link: {
      label: "Salesforce link"
      url: "https://deel.lightning.force.com/lightning/{{ value }}"
    }
  }

  dimension: outreach_user_name {
    group_label: "Outreach User Details"
    type: string
    sql: ${TABLE}.outreach_user_name ;;
    description: "Outreach User name"
  }

  dimension: outreach_user_email {
    group_label: "Outreach User Details"
    type: string
    sql: ${TABLE}.outreach_user_email ;;
    description: "Outreach User email"
  }

  dimension: outreach_region {
    group_label: "Outreach User Details"
    type: string
    sql: ${TABLE}.outreach_region ;;
    description: "Outreach User region"
  }

  dimension: outreach_sub_region {
    group_label: "Outreach User Details"
    type: string
    sql: ${TABLE}.outreach_sub_region ;;
    description: "Outreach User sub region"
  }

  dimension: outreach_prospect_id {
    type: number
    group_label: "IDs"
    sql: ${TABLE}.outreach_prospect_id ;;
    description: "Outreach ID of the prospect. Prospect in Outreach is considered to be the Contact."
    link: {
      label: "Outreach Prospect link"
      url: "https://web.outreach.io/prospects/{{ value }}/overview"
    }

  }

  dimension: prospect_company {
    group_label: "Contact Details"
    type: string
    sql: ${TABLE}.prospect_company ;;
    description: "Name of the company the prospect is from"
  }

  dimension: prospect_name {
    group_label: "Contact Details"
    type: string
    sql: ${TABLE}.prospect_name ;;
    description: "Name of the prospect"
  }

  dimension: prospect_job_title {
    group_label: "Contact Details"
    type: string
    sql: ${TABLE}.propsect_job_title ;;
    description: "Job of the prospect"
  }

  dimension: call_purpose {
    group_label: "Call Details"
    type: string
    sql: ${TABLE}.call_purpose ;;
    description: "Name of the purpose of the call e.g. Discovery Call, Demo Call"
  }

  dimension: call_disposition {
    group_label: "Call Details"
    type: string
    sql: ${TABLE}.call_disposition ;;
    description: "Details of the outcome of the call e.g. Answered - Meeting Set, Bad Timing-Call Back Later"
  }

  dimension: tag_array {
    label: "Call Tags"
    group_label: "Call Details"
    type: string
    sql: ${TABLE}.tag_array ;;
    description: "List of all tags on the call"
  }

#}

}
