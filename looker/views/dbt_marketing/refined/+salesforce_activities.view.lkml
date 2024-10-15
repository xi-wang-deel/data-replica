include: "/looker/views/dbt_marketing/base/salesforce_activities.view.lkml"
view: +salesforce_activities {

  dimension: d_completed_date {
    group_label: "Dynamic Dimension"
    sql:
      case
        when {% parameter salesforce_activities.period_component %} = 'Date' then  to_char(${completed_date})
        when {% parameter salesforce_activities.period_component %} = 'Week' then  to_char(${completed_week})
        when {% parameter salesforce_activities.period_component %} = 'Month' then to_char(${completed_month})
        when {% parameter salesforce_activities.period_component %} = 'Quarter' then to_char(${completed_quarter})
      end ;;
  }

  ########################
  #---   PARAMETERS   ---#
  ########################

  parameter: period_component {
    group_label: "Parameters"
    type: string
    allowed_value: {label: "Date" value: "Date"}
    allowed_value: {label: "Week" value: "Week"}
    allowed_value: {label: "Month" value: "Month"}
    allowed_value: {label: "Quarter" value: "Quarter"}
  }

#######################
#   CUSTOM MEASURES   #
#######################
  measure: num_activities {
    description: "The number of Activites (events/calls) undertaken"
    label: "# Activities"
    type: count
    drill_fields: [drill_set*]
  }

  measure: num_contacts {
    description: "The number of Salesforce Contacts contacted"
    type: count_distinct
    sql: ${contact_id} ;;
  }

  measure: num_activity_types {
    label: "# Activity Types"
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
    drill_fields: [drill_set*]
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
    drill_fields: [drill_set*]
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
    sql: max(case when ${activity_type} = 'Call' then ${activity_date} end) ;;
  }

  measure: last_activity_date {
    description: "Date of the last activity"
    type: date
    sql: max(case when ${is_past} then ${activity_date} end) ;;
  }

  set: drill_set {
    fields: [activity_id, account_id, subject, activity_date, activity_category, activity_sub_category]
  }


}
