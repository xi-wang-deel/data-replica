include: "/looker/views/dbt_success/base/vitally_objects.view.lkml"

view: +vitally_objects {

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
    filters: [category_id: "8470bd7e-e1f6-4aba-96ab-c1d6cfb60eef", is_completed: "Yes"]
    drill_fields: [object_details*]
  }

  measure: pct_meetings_completed {
    group_label: "Leaderboard Measures"
    type: number
    value_format_name: percent_0
    sql: (${count_meetings_completed}) / nullif(${count_meetings}, 0) ;;
    link: {label: "Percentage Details" url: "{{ count_meetings._link }}"}
  }

  measure: count_unique_orgs_business_reviews {
    group_label: "Leaderboard Measures"
    description: "Count of unique organizations with a completed business review type note."
    type: count_distinct
    filters: [category_id: "be11fc40-1645-48a9-bea9-97faab6980be", is_completed: "Yes"]
    sql: ${organization_id} ;;
    drill_fields: [org_details*]
  }

  measure: count_business_reviews {
    group_label: "Leaderboard Measures"
    description: "Count of business reviews type note."
    type: count
    filters: [category_id: "be11fc40-1645-48a9-bea9-97faab6980be"]
    drill_fields: [object_details*]
  }

  measure: count_business_reviews_completed {
    group_label: "Leaderboard Measures"
    description: "Count of completed business reviews type note."
    type: count
    filters: [category_id: "be11fc40-1645-48a9-bea9-97faab6980be", is_completed: "Yes"]
    drill_fields: [object_details*]
  }

  measure: pct_business_reviews_completed {
    group_label: "Leaderboard Measures"
    type: number
    value_format_name: percent_0
    sql: (${count_business_reviews_completed}) / nullif(${count_business_reviews}, 0) ;;
    link: {label: "Percentage Details" url: "{{ count_business_reviews._link }}"}
  }

  measure: count_csql_partner_migration{
    group_label: "Leaderboard Measures"
    label: "Count CSQL Partner Migration"
    description: "Count of partner transitions type note."
    type: count
    filters: [category_id: "d5b3d7fc-6fa3-488e-b365-aa9cae1e4e85"]
    drill_fields: [object_details*]
  }

  measure: count_csql_partner_migration_completed{
    group_label: "Leaderboard Measures"
    label: "Count CSQL Partner Migration Completed"
    description: "Count of completed partner transitions type note."
    type: count
    filters: [category_id: "d5b3d7fc-6fa3-488e-b365-aa9cae1e4e85", is_completed: "Yes"]
    drill_fields: [object_details*]
  }

  measure: pct_csql_partner_migration_completed{
    group_label: "Leaderboard Measures"
    label: "Pct CSQL Partner Migration Completed"
    type: number
    value_format_name: percent_0
    sql: (${count_csql_partner_migration_completed}) / nullif(${count_csql_partner_migration}, 0) ;;
    # filters: [category_id: "d5b3d7fc-6fa3-488e-b365-aa9cae1e4e85"]
    link: {label: "Percentage Details" url: "{{ count_csql_partner_migration._link }}"}
  }

  measure: count_csql {
    group_label: "Leaderboard Measures"
    label: "Count CSQL"
    description: "Count of expansion growth and led expansion type notes."
    type: count
    filters: [category_id: "bb1848a5-8c8c-4055-a150-9c9c5a44195b, e9767656-c5ed-4375-8c7c-4d4297770942"]
    drill_fields: [object_details*]
  }

  measure: count_csql_completed {
    group_label: "Leaderboard Measures"
    label: "Count CSQL Completed"
    description: "Count of completed expansion growth and led expansion type notes."
    type: count
    filters: [category_id: "bb1848a5-8c8c-4055-a150-9c9c5a44195b, e9767656-c5ed-4375-8c7c-4d4297770942", is_completed: "Yes"]
    drill_fields: [object_details*]
  }

  measure: pct_csql_completed {
    group_label: "Leaderboard Measures"
    label: "Pct CSQL Completed"
    type: number
    value_format_name: percent_0
    sql: (${count_csql_completed}) / nullif(${count_csql}, 0) ;;
    # filters: [category_id: "bb1848a5-8c8c-4055-a150-9c9c5a44195b, e9767656-c5ed-4375-8c7c-4d4297770942"]
    link: {label: "Percentage Details" url: "{{ count_csql._link }}"}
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
    type: number
    value_format_name: percent_0
    sql: (${count_notes_completed}) / nullif(${count_notes}, 0) ;;
    # filters: [type: "note", category_id: "-8470bd7e-e1f6-4aba-96ab-c1d6cfb60eef, -be11fc40-1645-48a9-bea9-97faab6980be, -bb1848a5-8c8c-4055-a150-9c9c5a44195b, -e9767656-c5ed-4375-8c7c-4d4297770942"]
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

  measure: pct_tasks_completed {
    group_label: "Leaderboard Measures"
    type: number
    value_format_name: percent_0
    sql: (${count_tasks_completed}) / nullif(${count_tasks}, 0) ;;
    # filters: [type: "task"]
    link: {label: "Percentage Details" url: "{{ count_tasks._link }}&f[vitally_objects.object_type]=\"task\""}
  }

  measure: count_tasks {
    group_label: "Leaderboard Measures"
    description: "Count of objects type task."
    type: count
    filters: [type: "task"]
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
    type: number
    value_format_name: percent_0
    sql:  (${count_overdue_tasks}) / nullif(${count_tasks}, 0) ;;
    # filters: [type: "task"]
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
      category_name,
      count
    ]
  }

}
