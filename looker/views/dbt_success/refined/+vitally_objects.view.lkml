include: "/looker/views/dbt_success/base/vitally_objects.view.lkml"

view: +vitally_objects {

  dimension_group: in_onboarding {
    group_label: "Onboarding Dimensions"
    description: "Time between obm assigned date and the onboarding completion date."
    type: duration
    intervals: [day]
    sql_start: ${obm_assigned_date} ;;
    sql_end: ${onboarding_complete_date};;
  }

  dimension: is_onboarding_under_10d {
    group_label: "Onboarding Dimensions"
    description: "Returns TRUE when days in onboarding is less than or equal to 10."
    type: yesno
    sql: ${days_in_onboarding} <= 10 ;;
  }

  dimension: is_onboarding_under_14d {
    group_label: "Onboarding Dimensions"
    description: "Returns TRUE when days in onboarding is less than or equal to 14."
    type: yesno
    sql: ${days_in_onboarding} <= 14 ;;
  }

  dimension: is_onboarding_complete {
    group_label: "Onboarding Dimensions"
    description: "Returns TRUE when onboarding status is in ('Onboarding Complete', 'Onboarding Complete - Never Paid')"
    type: yesno
    sql: ${onboarding_status} in ('Onboarding Complete', 'Onboarding Complete - Never Paid', 'Self Onboarding - Never Paid', 'Self Onboarding Complete') ;;
  }

  measure: count_unique_orgs_onboarding_abandoned {
    group_label: "Onboarding Measures"
    description: "Count of unique organizations where is_onboarding_abandoned equals TRUE."
    type: count_distinct
    filters: [is_current_assignment: "Yes", is_onboarding_abandoned: "Yes"]
    sql: ${organization_id} ;;
    drill_fields: [organization_id, organization.company_name, assignee_name, assignee_email, is_onboarding_abandoned, is_onboarding_abandonment_addressable, onboarding_abandonment_date]
  }

  measure: count_unique_orgs_onboarding_abandonment_addressable{
    group_label: "Onboarding Measures"
    description: "Count of unique organizations where is_onboarding_abandonment_addressable equals TRUE."
    type: count_distinct
    filters: [is_current_assignment: "Yes", is_onboarding_abandonment_addressable: "Yes"]
    sql: ${organization_id} ;;
    drill_fields: [organization_id, organization.company_name, assignee_name, assignee_email, is_onboarding_abandoned, is_onboarding_abandonment_addressable, onboarding_abandonment_date]
  }

  measure: pct_orgs_onboarding_abandonment_addressable {
    group_label: "Onboarding Measures"
    description: "Percent of organizations that had addressable onboarding abandonment, out of all abandoned onboarding.."
    type: number
    value_format_name: percent_0
    sql:  (${count_unique_orgs_onboarding_abandonment_addressable}) / nullif(${count_unique_orgs_onboarding_abandoned}, 0) ;;
    link: {label: "Pct Onboarding Abandonment Addressable by CSM"      url: "{{ drill_pct_orgs_onboarding_abandonment_addressable._link }}&sorts=vitally_objects.pct_orgs_onboarding_complete_under_10d+desc"}
    link: {label: "Organization Details"      url: "{{ count_unique_orgs_onboarding_abandoned._link }}&sorts=vitally_objects.assignee_name+asc"}
  }

  measure: drill_pct_orgs_onboarding_abandonment_addressable {
    drill_fields: [assignee_name, assignee_email, count_unique_orgs_onboarding_abandoned, count_unique_orgs_onboarding_abandonment_addressable, pct_orgs_onboarding_abandonment_addressable]
    hidden:yes
    type: sum
    filters: [is_current_assignment: "Yes", is_onboarding_abandoned: "Yes"]
    sql: 1 ;;
  }


  measure: sum_initial_mrr {
    group_label: "Onboarding Measures"
    description: "Sum of initial MRR value pulled from Salesforce sfdc.Initial_MRR__c field"
    type: sum_distinct
    value_format: "0.00"
    filters: [is_current_assignment: "Yes"]
    sql_distinct_key: ${organization_id} ;;
    sql: ${TABLE}."INITIAL_MRR" ;;
  }

  measure: sum_initial_mrr_onboarding_complete {
    group_label: "Onboarding Measures"
    description: "Sum of initial MRR value pulled from Salesforce sfdc.Initial_MRR__c field. Only considering cases where current assignment is true, and onboarding is complete."
    type: sum_distinct
    value_format: "0.00"
    filters: [is_current_assignment: "Yes",  is_onboarding_complete: "Yes"]
    sql_distinct_key: ${organization_id} ;;
    sql: ${TABLE}."INITIAL_MRR" ;;
    drill_fields: [organization_id, organization.company_name, assignee_name, assignee_email, onboarding_complete_date, sum_initial_mrr_onboarding_complete]
    link: {label: "Initial MRR by CSM"      url: "{{ sum_initial_mrr_by_csm._link }}&sorts=vitally_objects.sum_initial_mrr_onboarding_complete+desc"}
  }
  measure: sum_initial_mrr_by_csm {
    drill_fields: [assignee_name, assignee_email, sum_initial_mrr_onboarding_complete, count_unique_orgs_onboarding_complete]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: count_unique_orgs_onboarding_complete{
    group_label: "Onboarding Measures"
    description: "Count of unique organizations with onboarding complete. Only accounting for currently assigned organizations."
    type: count_distinct
    value_format: "0.00"
    filters: [is_current_assignment: "Yes", is_onboarding_complete: "Yes"]
    sql: ${organization_id} ;;
    drill_fields: [organization_id, organization.company_name, assignee_name, assignee_email, onboarding_complete_date, count_unique_orgs_onboarding_complete]
    link: {label: "Orgs Onboarded by CSM"      url: "{{ count_unique_orgs_onboarding_complete_by_csm._link }}&sorts=vitally_objects.count_unique_orgs_onboarding_complete+desc"}
  }
  measure: count_unique_orgs_onboarding_complete_by_csm {
    drill_fields: [assignee_name, assignee_email, count_unique_orgs_onboarding_complete]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: count_unique_orgs_onboarding_complete_under_10d {
    group_label: "Onboarding Measures"
    description: "Count of unique organization with onboarding complete and onboarding completed in 10 days or less. Only accounting for currently assigned organizations."
    type: count_distinct
    value_format: "0.00"
    filters: [is_current_assignment: "Yes", is_onboarding_under_10d: "Yes", is_onboarding_complete: "Yes"]
    sql: ${organization_id} ;;
    drill_fields: [organization_id, organization.company_name, assignee_name, assignee_email, obm_assigned_date, onboarding_complete_date, count_unique_orgs_onboarding_complete_under_10d]
    link: {label: "Orgs Onboarded Under 10D by CSM"      url: "{{ count_unique_orgs_onboarding_complete_under_10d_by_csm._link }}&sorts=vitally_objects.count_unique_orgs_onboarding_complete_under_10d+desc"}
  }
  measure: count_unique_orgs_onboarding_complete_under_10d_by_csm {
    drill_fields: [assignee_name, assignee_email, count_unique_orgs_onboarding_complete_under_10d]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: count_unique_orgs_onboarding_complete_under_14d {
    group_label: "Onboarding Measures"
    description: "Count of unique organization with onboarding complete and onboarding completed in 14 days or less. Only accounting for currently assigned organizations."
    type: count_distinct
    value_format: "0.00"
    filters: [is_current_assignment: "Yes", is_onboarding_under_14d: "Yes", is_onboarding_complete: "Yes"]
    sql: ${organization_id} ;;
    drill_fields: [organization_id, organization.company_name, assignee_name, assignee_email, obm_assigned_date, onboarding_complete_date, count_unique_orgs_onboarding_complete_under_14d]
    link: {label: "Orgs Onboarded Under 14D by CSM"      url: "{{ count_unique_orgs_onboarding_complete_under_14d_by_csm._link }}&sorts=vitally_objects.count_unique_orgs_onboarding_complete_under_14d+desc"}
  }
  measure: count_unique_orgs_onboarding_complete_under_14d_by_csm {
    drill_fields: [assignee_name, assignee_email, count_unique_orgs_onboarding_complete_under_14d]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: pct_orgs_onboarding_complete_under_10d {
    group_label: "Onboarding Measures"
    description: "Percent of organization onboarded in 10 days or less, out of onboarding organizations."
    type: number
    value_format_name: percent_0
    sql:  (${count_unique_orgs_onboarding_complete_under_10d}) / nullif(${count_unique_orgs_onboarding_complete}, 0) ;;
    link: {label: "Pct Onboarded Under 10D by CSM"      url: "{{ drill_pct_orgs_onboarding_complete_under_10d_by_csm._link }}&sorts=vitally_objects.pct_orgs_onboarding_complete_under_10d+desc"}
    link: {label: "Organization Details"      url: "{{ drill_pct_orgs_onboarding_complete_under_10d_by_organization._link }}&sorts=vitally_objects.assignee_name+asc"}
  }
  measure: drill_pct_orgs_onboarding_complete_under_10d_by_organization {
    drill_fields: [organization_id, organization.company_name, assignee_name, assignee_email, obm_assigned_date, onboarding_complete_date, pct_orgs_onboarding_complete_under_10d]
    hidden:yes
    type: sum
    filters: [is_current_assignment: "Yes", is_onboarding_complete: "Yes"]
    sql: 1 ;;
  }
  measure: drill_pct_orgs_onboarding_complete_under_10d_by_csm {
    drill_fields: [assignee_name, assignee_email, count_unique_orgs_onboarding_complete, count_unique_orgs_onboarding_complete_under_10d, pct_orgs_onboarding_complete_under_10d]
    hidden:yes
    type: sum
    filters: [is_current_assignment: "Yes", is_onboarding_complete: "Yes"]
    sql: 1 ;;
  }

  measure: pct_orgs_onboarding_complete_under_14d {
    group_label: "Onboarding Measures"
    description: "Percent of organization onboarded in 14 days or less, out of onboarding organizations."
    type: number
    value_format_name: percent_0
    sql:  (${count_unique_orgs_onboarding_complete_under_14d}) / nullif(${count_unique_orgs_onboarding_complete}, 0) ;;
    link: {label: "Pct Onboarded Under 14D by CSM"      url: "{{ drill_pct_orgs_onboarding_complete_under_14d_by_csm._link }}&sorts=vitally_objects.pct_orgs_onboarding_complete_under_14d+desc"}
    link: {label: "Organization Details"      url: "{{ drill_pct_orgs_onboarding_complete_under_14d_by_organization._link }}&sorts=vitally_objects.assignee_name+asc"}
  }
  measure: drill_pct_orgs_onboarding_complete_under_14d_by_organization {
    drill_fields: [organization_id, organization.company_name, assignee_name, assignee_email, obm_assigned_date, onboarding_complete_date, days_in_onboarding, is_onboarding_under_14d]
    hidden:yes
    type: sum
    filters: [is_current_assignment: "Yes", is_onboarding_complete: "Yes"]
    sql: 1 ;;
  }
  measure: drill_pct_orgs_onboarding_complete_under_14d_by_csm {
    drill_fields: [assignee_name, assignee_email, count_unique_orgs_onboarding_complete, count_unique_orgs_onboarding_complete_under_14d, pct_orgs_onboarding_complete_under_14d]
    hidden:yes
    type: sum
    filters: [is_current_assignment: "Yes", is_onboarding_complete: "Yes"]
    sql: 1 ;;
  }

  measure: average_health_score {
    group_label: "Leaderboard Measures"
    description: "Average Vitally health score across currently assigned organizations."
    type: average_distinct
    value_format: "0.00"
    filters: [is_current_assignment: "Yes"]
    sql_distinct_key: ${organization_id} ;;
    sql: ${TABLE}."HEALTH_SCORE" ;;
    drill_fields: [org_health_score*]
  }

  measure: count_unique_orgs_contacted_last_30d {
    group_label: "Leaderboard Measures"
    description: "Count of unique currently assigned organizations with an outbound message to the customer in the last 30 days."
    type: count_distinct
    filters: [has_csm_sent_in_last_30d: "Yes", is_current_assignment: "Yes"]
    sql: ${organization_id} ;;
    drill_fields: [org_details*]
  }

  measure: pct_unique_orgs_contacted_last_30d {
    group_label: "Leaderboard Measures"
    description: "Percent of currently assigned organizations that have been contracted in the last 30 days."
    type: number
    value_format_name: percent_0
    sql: (${count_unique_orgs_contacted_last_30d}) / nullif(${count_unique_orgs}, 0) ;;
    link: {label: "Client Base Engaged by CSM"      url: "{{ drill_pct_contacted_by_csm._link }}&sorts=vitally_objects.pct_unique_orgs_contacted_last_30d+desc"}
    link: {label: "Organization Details"      url: "{{ drill_pct_contacted_by_organization._link }}&sorts=vitally_objects.assignee_name+asc"}
  }
  measure: drill_pct_contacted_by_organization {
    drill_fields: [organization_id, organization.company_name, assignee_name, last_csm_message_received_date, last_csm_message_sent_date, has_csm_sent_in_last_30d, count_unique_orgs_contacted_last_30d, count_unique_orgs, pct_unique_orgs_contacted_last_30d]
    hidden:yes
    type: sum
    filters: [is_current_assignment: "Yes"]
    sql: 1 ;;
  }
  measure: drill_pct_contacted_by_csm {
    drill_fields: [assignee_name, assignee_email, count_unique_orgs_contacted_last_30d, count_unique_orgs, pct_unique_orgs_contacted_last_30d]
    hidden:yes
    type: sum
    filters: [is_current_assignment: "Yes"]
    sql: 1 ;;
  }

  measure: count_unique_orgs_responded_last_30d {
    group_label: "Leaderboard Measures"
    description: "Count of unique currently assigned organizations with an inbound message from the customer in the last 30 days."
    type: count_distinct
    filters: [has_csm_received_in_last_30d: "Yes", is_current_assignment: "Yes"]
    sql: ${organization_id} ;;
    drill_fields: [org_details*]
  }

  measure: count_unique_orgs {
    group_label: "Leaderboard Measures"
    description: "Count of unique orgs currently assigned, based on current Vitally API data. We check all accounts and utilize the SF_CSM_ID field."
    type: count_distinct
    filters: [is_current_assignment: "Yes"]
    sql: ${organization_id} ;;
    drill_fields: [org_health_score*]
  }

  measure: count_unique_orgs_meetings {
    group_label: "Leaderboard Measures"
    description: "Count of unique organizations with a completed meeting type note."
    type: count_distinct
    filters: [category_id: "8470bd7e-e1f6-4aba-96ab-c1d6cfb60eef", is_completed: "Yes"]
    sql: ${organization_id} ;;
    drill_fields: [org_details*]
  }

  measure: count_meetings {
    group_label: "Leaderboard Measures"
    description: "Count of meetings type note."
    type: count
    filters: [category_id: "8470bd7e-e1f6-4aba-96ab-c1d6cfb60eef"]
    drill_fields: [object_details*]
  }

  measure: count_meetings_completed {
    group_label: "Leaderboard Measures"
    description: "Count of completed meetings type note."
    type: count
    filters: [category_id: "8470bd7e-e1f6-4aba-96ab-c1d6cfb60eef"]
    drill_fields: [object_details*]
  }

  measure: pct_meetings_completed {
    group_label: "Leaderboard Measures"
    description: "Percent of completed meetings type note."
    type: number
    value_format_name: percent_0
    sql: (${count_meetings_completed}) / nullif(${count_meetings}, 0) ;;
    link: {label: "Percentage Details" url: "{{ count_meetings._link }}"}
  }

  measure: count_unique_orgs_business_reviews {
    group_label: "Leaderboard Measures"
    description: "Count of unique organizations with a completed business review type note."
    type: count_distinct
    filters: [category_id: "be11fc40-1645-48a9-bea9-97faab6980be", is_completed: "Yes", is_qbr_declined: "No"]
    sql: ${organization_id} ;;
    drill_fields: [org_details*]
  }

  measure: count_business_reviews {
    group_label: "Leaderboard Measures"
    description: "Count of business reviews type note."
    type: count
    filters: [category_id: "be11fc40-1645-48a9-bea9-97faab6980be", is_qbr_declined: "No"]
    drill_fields: [object_details*]
  }

  measure: count_business_reviews_completed {
    group_label: "Leaderboard Measures"
    description: "Count of completed business reviews type note."
    type: count
    filters: [category_id: "be11fc40-1645-48a9-bea9-97faab6980be", is_completed: "Yes", is_qbr_declined: "No"]
    drill_fields: [object_details*]
    link: {label: "QBRs Completed by CSM"      url: "{{ count_business_reviews_by_csm._link }}&sorts=vitally_objects.count_business_reviews_completed+desc"}
  }

  measure: count_business_reviews_by_csm {
    drill_fields: [assignee_name, assignee_email, count_unique_orgs_business_reviews, count_business_reviews_completed, count_business_reviews]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: pct_business_reviews_completed {
    group_label: "Leaderboard Measures"
    description: "Percent of business reviews type note."
    type: number
    value_format_name: percent_0
    sql: (${count_business_reviews_completed}) / nullif(${count_business_reviews}, 0) ;;
    link: {label: "Percentage Details" url: "{{ count_business_reviews._link }}"}
  }

  measure: sum_forecast_eor_offboardings_last_30d {
    group_label: "Leaderboard Measures"
    label: "Sum Forecast EOR Offboardings Last 30d"
    description: "Sum of number of eors for notes with offboarding date in last 30 days."
    type: sum
    filters: [is_offboarded_in_last_30d: "Yes"]
    sql: ${number_of_eors} ;;
    drill_fields: [object_details*, offboarding_date, sum_forecast_eor_offboardings_last_30d]
  }

  measure: count_notes_completed {
    group_label: "Leaderboard Measures"
    description: "Count of notes that have a completed date recorded. Excluding meetings, CSQL, and business reviews."
    type: count
    filters: [is_completed: "Yes", type: "note", category_id: "-8470bd7e-e1f6-4aba-96ab-c1d6cfb60eef, -be11fc40-1645-48a9-bea9-97faab6980be, -bb1848a5-8c8c-4055-a150-9c9c5a44195b, -e9767656-c5ed-4375-8c7c-4d4297770942"]
    drill_fields: [object_details*]
  }

  measure: pct_notes_completed {
    group_label: "Leaderboard Measures"
    description: "Percent of notes that have a completed date recorded. Excluding meetings, CSQL, and business reviews."
    type: number
    value_format_name: percent_0
    sql: (${count_notes_completed}) / nullif(${count_notes}, 0) ;;
    link: {label: "Percentage Details" url: "{{ count_notes._link }}"}
  }

  measure: count_notes {
    group_label: "Leaderboard Measures"
    description: "Count of objects type note. Excluding meetings, CSQL, and business reviews."
    type: count
    filters: [type: "note", category_id: "-8470bd7e-e1f6-4aba-96ab-c1d6cfb60eef, -be11fc40-1645-48a9-bea9-97faab6980be, -bb1848a5-8c8c-4055-a150-9c9c5a44195b, -e9767656-c5ed-4375-8c7c-4d4297770942"]
    drill_fields: [object_details*]
  }

  measure: count_tasks_completed {
    group_label: "Leaderboard Measures"
    description: "Count of tasks that have a completed date recorded."
    type: count
    filters: [is_completed: "Yes", type: "task"]
    drill_fields: [object_details*]
  }

  measure: count_tasks_incomplete {
    group_label: "Leaderboard Measures"
    description: "Count of tasks that are not completed."
    type: count
    filters: [is_completed: "No", type: "task"]
    drill_fields: [object_details*]
  }

  measure: pct_tasks_completed {
    group_label: "Leaderboard Measures"
    description: "Percent of tasks that have a completed date recorded."
    type: number
    value_format_name: percent_0
    sql: (${count_tasks_completed}) / nullif(${count_tasks}, 0) ;;
    # filters: [type: "task"]
    link: {label: "Percentage Details" url: "{{ count_tasks._link }}&f[vitally_objects.object_type]=\"task\""}
  }

  dimension: is_late {
    group_label: "Object Dimensions"
    description: "Returns TRUE when a vitally object is completed after its due date, OR if it is incomplete and past its due date."
    type: yesno
    sql: (${vitally_objects.is_completed} = 'No'and ${vitally_objects.due_date} < current_date())
      or (${vitally_objects.due_date} < ${vitally_objects.completed_date} and ${vitally_objects.is_completed} = 'Yes') ;;
  }

  measure: count_tasks {
    group_label: "Leaderboard Measures"
    description: "Count of objects type task."
    type: count
    filters: [type: "task"]
    drill_fields: [object_details*]
  }

  measure: count_late_tasks {
    group_label: "Leaderboard Measures"
    description: "Count of tasks on Vitally that are completed after their due date OR incomplete and past their due date."
    type: count
    filters: [type: "task", is_late: "Yes"]
    drill_fields: [object_details*]
  }

  measure: count_late_tasks_completed {
    group_label: "Leaderboard Measures"
    description: "Count of tasks on Vitally that are completed after their due date."
    type: count
    filters: [type: "task", is_late: "Yes", is_completed: "Yes"]
    drill_fields: [object_details*]
  }

  measure: count_overdue_tasks {
    group_label: "Leaderboard Measures"
    description: "Count of incomplete tasks that are past their due date."
    type: count
    filters: [type: "task", is_overdue: "Yes"]
    drill_fields: [object_details*]
  }

  measure: pct_overdue_tasks {
    group_label: "Leaderboard Measures"
    description: "Percent of incomplete tasks that are past their due date."
    type: number
    value_format_name: percent_0
    sql:  (${count_overdue_tasks}) / nullif(${count_tasks}, 0) ;;
    link: {label: "Percentage Details" url: "{{ dummy_overdue_task_details._link }}"}
  }

  measure: dummy_overdue_task_details {
    hidden: yes
    type: sum
    sql: 1 ;;
    filters: [type: "task"]
    # apply filtering on dummy task with drill options - issue with filtering drill on measure type number
    drill_fields: [object_details*, is_overdue]
  }

  measure: count_esc_operations_feedback {
    group_label: "Leaderboard Measures"
    description: "Count of operational feedback notes."
    type: count
    filters: [category_id: "ae2443f2-fcb0-4480-a0d5-fe872d5537a6"]
    drill_fields: [object_details*]
  }

  measure: count_esc_product_feedback {
    group_label: "Leaderboard Measures"
    description: "Count of product feedback notes."
    type: count
    filters: [category_id: "b7bfdd05-2832-4a8b-830b-311eb7f4ab37"]
    drill_fields: [object_details*]
  }

  set: object_details {
    fields: [
      vitally_object_id,
      organization.company_name,
      type,
      vitally_link,
      assignee_name,
      category_name,
      title,
      tags,
      project_name,
      created_date,
      due_date,
      completed_date
    ]
  }

  set: org_details {
    fields: [
      organization_id,
      organization.company_name,
      assignee_name,
      last_csm_message_received_date,
      last_csm_message_sent_date,
      count_vitally_objects
    ]
  }

  set: org_health_score {
    fields: [
      organization_id,
      organization.company_name,
      assignee_name,
      health_score,
      count_vitally_objects
    ]
  }




}
