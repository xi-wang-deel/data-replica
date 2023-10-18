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

  measure: num_contacts {
    description: "The number of Salesforce Contacts contacted"
    type: count_distinct
    sql: ${contact_id} ;;
  }

  measure: num_activity_sub_categories {
    description: "The number of distinct types of activity sub-categories (e.g. Email, Call, Event) undertaken"
    type: count_distinct
    sql: ${activity_sub_category} ;;
  }

  measure: num_calls {
    description: "The number of distinct types of activity sub-categories (e.g. Email, Call, Event) undertaken"
    type: count
    filters: [
      activity_sub_category: "Call"
    ]
  }

  measure: num_calls_over_three_minutes {
    description: "Number of calls lasting more than three minutes"
    type: count
    filters: [
      activity_sub_category: "Call"
    ]
  }

  measure: num_emails {
    description: "The number of distinct types of activity sub-categories (e.g. Email, Call, Event) undertaken"
    type: count
    filters: [
      activity_sub_category: "Email"
    ]
  }

  measure: num_others {
    description: "The number of distinct types of activity sub-categories (e.g. Email, Call, Event) undertaken"
    type: count
    filters: [
      activity_sub_category: "-Email, -Call"
    ]
  }

  measure: last_call_date {
    description: "Date of the last call"
    type: date
    sql: max(case when ${activity_sub_category} = 'Call' then ${completed_date} end) ;;
  }

  measure: last_activity_date {
    description: "Date of the last activity"
    type: date
    sql: max(case when ${is_past} then ${completed_date} end) ;;
  }


}
