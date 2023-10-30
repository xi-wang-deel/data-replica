include: "/looker/views/dbt_marketing/base/tmp_salesforce_activities.view.lkml"
view: +tmp_salesforce_activities {

#######################
#  CUSTOM DIMENSIONS  #
#######################

dimension: has_opportunity {
  description: "True if the account has an associated opportunity"
  type: yesno
  sql: ${salesforce_opportunities.opportunity_id} is not null ;;
}

#######################
#   CUSTOM MEASURES   #
#######################
  measure: num_activities {
    description: "The number of Activites (events/calls) undertaken"
    type: count
  }

  measure: max_pre_qualification_fields_populated {
    type: max
    sql: ${salesforce_opportunities.avg_pre_qualification_fields_populated} ;;
    value_format_name: percent_0
  }

  measure: min_pre_qualification_fields_populated {
    type: min
    sql: ${salesforce_opportunities.avg_pre_qualification_fields_populated} ;;
    value_format_name: percent_0
  }

  measure: avg_pre_qualification_fields_populated {
    type: average
    sql: ${salesforce_opportunities.avg_pre_qualification_fields_populated} ;;
    value_format_name: percent_0
  }

  measure: num_contacts {
    description: "The number of Salesforce Contacts contacted"
    type: count_distinct
    sql: ${contact_id} ;;
  }

  measure: num_activity_types {
    description: "The number of distinct types of activity types (e.g. Email, Call, Event) undertaken"
    type: count_distinct
    sql: ${activity_type} ;;
  }

  measure: num_calls {
    description: "The number of activities where activity type = Call"
    type: count
    filters: [
      activity_type: "Call"
    ]
  }

  measure: num_calls_over_three_minutes {
    description: "Number of calls lasting more than three minutes"
    type: count
    filters: [
      activity_type: "Call",
      is_more_than_three_mins: "Yes"
    ]
  }

  measure: num_emails {
    description: "The number of distinct types of activity sub-categories (e.g. Email, Call, Event) undertaken"
    type: count
    filters: [
      activity_type: "Email"
    ]
  }

  measure: num_others {
    description: "The number of distinct types of activity sub-categories (e.g. Email, Call, Event) undertaken"
    type: count
    filters: [
      activity_type: "-Email, -Call"
    ]
  }

  measure: last_call_date {
    description: "Date of the last call"
    type: date
    sql: max(case when ${activity_type} = 'Call' then ${completed_date} end) ;;
  }

  measure: last_activity_date {
    description: "Date of the last activity"
    type: date
    sql: max(case when ${is_past} then ${completed_date} end) ;;
  }


}
