include: "/looker/views/dbt_sales/base/outreach_calls.view.lkml"


view: +outreach_calls {

  ########################
  #---   DIMENSIONS   ---#
  ########################

  dimension: call_duration_minutes {
    label: "Call Duration (Minutes)"
    group_label: "Call Details"
    description: "Call duration represents the difference between answered and completed."
    type: number
    value_format: "#,##0.00"
    sql: case when ${TABLE}.call_answered_at > ${TABLE}.call_completed_at then 0 else TIMESTAMPDIFF(MINUTE, ${TABLE}.call_answered_at, ${TABLE}.call_completed_at) end;;
  }

  dimension: d_created_date {
    group_label: "Dynamic Dimension"
    description: "Dynamic date based on Call Created Date"
    sql:
      case
        when {% parameter outreach_calls.period_component %} = 'Date' then  to_char(${call_created_date})
        when {% parameter outreach_calls.period_component %} = 'Week' then  to_char(${call_created_week})
        when {% parameter outreach_calls.period_component %} = 'Month' then to_char(${call_created_month})
        when {% parameter outreach_calls.period_component %} = 'Quarter' then to_char(${call_created_quarter})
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


  ########################
  #---     MEASURES   ---#
  ########################

  measure: total_calls {
      group_label: "Count"
      label: "# Calls"
      description: "Count distinct of Call ID"
      type: count_distinct
      sql: ${outreach_call_id}  ;;
      value_format_name: decimal_0
      drill_fields: [drill_down_set*]
  }

  measure: total_calls_connected {
    group_label: "Count"
    description: "Count distinct of Call ID when call disposition contains 'meeting' or 'answered'"
    label: "# Calls Connected"
    type: count_distinct
    sql: case
    when lower(${call_disposition}) like '%meeting%'
    or   lower(${call_disposition}) like '%answered%'
    then ${outreach_call_id} end ;;
    value_format_name: decimal_0
    drill_fields: [drill_down_set*]
  }

  measure: total_calls_with_meetings_scheduled {
    group_label: "Count"
    description: "Count distinct of Call ID when call disposition contains 'meeting'"
    label: "# Calls with Meetings Scheduled"
    type: count_distinct
    sql: case
          when lower(${call_disposition}) like '%meeting%'
          then ${outreach_call_id} end ;;
    value_format_name: decimal_0
    drill_fields: [drill_down_set*]
  }

  measure: total_calls_answered {
    group_label: "Count"
    label: "# Calls Answered"
    description: "Count distinct of Call Id when status = 'completed'"
    type: count_distinct
    sql: case when ${call_state} = 'completed' then ${outreach_call_id} end  ;;
    value_format_name: decimal_0
    drill_fields: [drill_down_set*]
  }

  measure: total_call_duration {
    group_label: "Call Duration"
    description: "Sum of Call Duration in minutes"
    type: sum
    sql: ${call_duration_minutes}  ;;
    value_format_name: decimal_0
    drill_fields: [drill_down_set*]
  }

  measure: avg_call_duration {
    group_label: "Call Duration"
    description: "Average of Call Duration in minutes"
    type: average
    sql: ${call_duration_minutes}  ;;
    value_format_name: decimal_0
    drill_fields: [drill_down_set*]
  }

  measure: median_call_duration {
    group_label: "Call Duration"
    description: "Median of Call duration in minutes"
    type: median
    sql: ${call_duration_minutes}  ;;
    value_format_name: decimal_0
    drill_fields: [drill_down_set*]
  }


  set: drill_down_set {
    fields: [
      dim_organization.organization_id,
      dim_organization.company_name,
      dim_organization.admin_org_link,
      salesforce_user_id.region,
      salesforce_user_id.sub_region,
      salesforce_user_id.segment,
      salesforce_user_id.manager_name,
      salesforce_user_id.name,

      outreach_prospect_id,
      prospect_name,
      prospect_job_title,
      outreach_call_id,
      call_disposition,
      call_state,
      call_purpose,
      call_notes,
      call_created_date,
      call_duration_minutes

      ]
  }

  }
