include: "/looker/views/dbt_success/base/vitally_objects.view.lkml"

view: +vitally_objects {

  parameter: start_date_dr1 {
    type: date
  }

  parameter: end_date_dr1 {
    type: date
  }

  dimension: is_created_date_filter_dr1 {
    group_label: "Leaderboard DR1 Dimensions"
    description: "Filter created date by setting the date range equal to date range in dr1 parameters."
    type: yesno
    sql: ${created_date} >= {% parameter start_date_dr1 %} and ${created_date} <= {% parameter end_date_dr1 %} ;;
  }

  dimension: is_due_date_filter_dr1 {
    group_label: "Leaderboard DR1 Dimensions"
    description: "Filter due date by setting the date range equal to date range in dr1 parameters."
    type: yesno
    sql: ${due_date} >= {% parameter start_date_dr1 %} and ${due_date} <= {% parameter end_date_dr1 %} ;;
  }

  measure: count_unique_orgs_with_object_dr1{
    group_label: "Leaderboard DR1 Measures"
    description: "Count of unique organizations with an object (not or task) present. Created during filtered date range dr1."
    type: count_distinct
    filters: [vitally_object_id: "-NULL", is_created_date_filter_dr1: "Yes"]
    sql: ${organization_id} ;;
    drill_fields: [org_details*]
  }

  dimension: is_current_organization_null {
    group_label: "Organization Dimensions"
    type: yesno
    sql: ${current_organization_id} is null ;;
  }

  dimension_group: in_onboarding {
    group_label: "Onboarding Dimensions"
    type: duration
    intervals: [day]
    sql_start: ${obm_assigned_date} ;;
    sql_end: ${onboarding_complete_date};;
  }

  dimension: is_onboarding_under_10d {
    group_label: "Onboarding Dimensions"
    type: yesno
    sql: ${days_in_onboarding} <= 10 ;;
  }

  dimension: is_onboarding_complete {
    group_label: "Onboarding Dimensions"
    type: yesno
    sql: ${onboarding_status} in ('Onboarding Complete', 'Onboarding Complete - Never Paid') ;;
  }

  measure: sum_initial_mrr {
    group_label: "Onboarding Measures"
    type: sum_distinct
    value_format: "0.00"
    filters: [is_current_organization_null: "No"]
    sql_distinct_key: ${current_organization_id} ;;
    sql: ${TABLE}."INITIAL_MRR" ;;
  }

  measure: sum_initial_mrr_onboarding_complete {
    group_label: "Onboarding Measures"
    type: sum_distinct
    value_format: "0.00"
    filters: [is_current_organization_null: "No",  is_onboarding_complete: "Yes"]
    sql_distinct_key: ${current_organization_id} ;;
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
    type: count_distinct
    value_format: "0.00"
    filters: [is_current_organization_null: "No", is_onboarding_complete: "Yes"]
    sql: ${current_organization_id} ;;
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
    type: count_distinct
    value_format: "0.00"
    filters: [is_current_organization_null: "No", is_onboarding_under_10d: "Yes", is_onboarding_complete: "Yes"]
    sql: ${current_organization_id} ;;
    drill_fields: [organization_id, organization.company_name, assignee_name, assignee_email, obm_assigned_date, onboarding_complete_date, count_unique_orgs_onboarding_complete_under_10d]
    link: {label: "Orgs Onboarded Under 10D by CSM"      url: "{{ count_unique_orgs_onboarding_complete_under_10d_by_csm._link }}&sorts=vitally_objects.count_unique_orgs_onboarding_complete_under_10d+desc"}
  }
  measure: count_unique_orgs_onboarding_complete_under_10d_by_csm {
    drill_fields: [assignee_name, assignee_email, count_unique_orgs_onboarding_complete_under_10d]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: pct_orgs_onboarding_complete_under_10d {
    group_label: "Onboarding Measures"
    type: number
    value_format_name: percent_0
    sql:  (${count_unique_orgs_onboarding_complete_under_10d}) / nullif(${count_unique_orgs_onboarding_complete}, 0) ;;
    drill_fields: [organization_id, organization.company_name, assignee_name, assignee_email, obm_assigned_date, onboarding_complete_date, pct_orgs_onboarding_complete_under_10d]
    link: {label: "Pct Onboarded Under 10D by CSM"      url: "{{ pct_orgs_onboarding_complete_under_10d_by_csm._link }}&sorts=vitally_objects.pct_orgs_onboarding_complete_under_10d+desc"}
  }
  measure: pct_orgs_onboarding_complete_under_10d_by_csm {
    drill_fields: [assignee_name, assignee_email, count_unique_orgs_onboarding_complete, count_unique_orgs_onboarding_complete_under_10d, pct_orgs_onboarding_complete_under_10d]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: average_health_score {
    group_label: "Leaderboard Measures"
    description: "Average Vitally health score across currently assigned organizations. This field does NOT account for the dr1 filtering."
    type: average_distinct
    value_format: "0.00"
    filters: [is_current_organization_null: "No"]
    sql_distinct_key: ${current_organization_id} ;;
    sql: ${TABLE}."HEALTH_SCORE" ;;
    drill_fields: [org_health_score*]
  }

  measure: count_unique_orgs_contacted_last_30d {
    group_label: "Leaderboard Measures"
    description: "Count of unique currently assigned organizations with an outbound message to the customer in the last 30 days. This field does NOT account for the dr1 filtering."
    type: count_distinct
    filters: [is_contacted_in_last_30d: "Yes", is_current_organization_null: "No"]
    sql: ${current_organization_id} ;;
    drill_fields: [org_details*]
  }

  measure: pct_unique_orgs_contacted_last_30d {
    group_label: "Leaderboard Measures"
    description: "Percent of currently assigned organizations that have been contracted in the last 30 days."
    type: number
    value_format_name: percent_0
    sql: (${count_unique_orgs_contacted_last_30d}) / nullif(${count_unique_orgs}, 0) ;;
    drill_fields: [organization_id, organization.company_name, assignee_name, last_outbound_message_date, is_contacted_in_last_30d, count_unique_orgs_contacted_last_30d, count_unique_orgs, pct_unique_orgs_contacted_last_30d]
    link: {label: "Client Base Engaged by CSM"      url: "{{ pct_contacted_by_csm._link }}&sorts=vitally_objects.pct_unique_orgs_contacted_last_30d+desc"}
  }

  measure: pct_contacted_by_csm {
    drill_fields: [assignee_name, assignee_email, count_unique_orgs_contacted_last_30d, count_unique_orgs, pct_unique_orgs_contacted_last_30d]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: count_unique_orgs_responded_last_30d {
    group_label: "Leaderboard Measures"
    description: "Count of unique currently assigned organizations with an inbound message from the customer in the last 30 days. This field does NOT account for the dr1 filtering."
    type: count_distinct
    filters: [has_responded_in_last_30d: "Yes", is_current_organization_null: "No"]
    sql: ${current_organization_id} ;;
    drill_fields: [org_details*]
  }

  measure: count_unique_orgs {
    group_label: "Leaderboard Measures"
    description: "Count of unique orgs currently assigned, based on current Vitally API data. We check all accounts and utilize the SF_CSM_ID field. This field does NOT account for the dr1 filtering."
    type: count_distinct
    filters: [is_current_organization_null: "No"]
    sql: ${current_organization_id} ;;
    drill_fields: [org_health_score*]
  }

  measure: count_unique_orgs_meetings_dr1 {
    group_label: "Leaderboard DR1 Measures"
    description: "Count of unique organizations with a completed meeting type note. Due during filtered date range dr1."
    type: count_distinct
    filters: [category_id: "8470bd7e-e1f6-4aba-96ab-c1d6cfb60eef", is_completed: "Yes", is_due_date_filter_dr1: "Yes"]
    sql: ${organization_id} ;;
    drill_fields: [org_details*]
  }

  measure: count_unique_orgs_meetings {
    group_label: "Leaderboard Measures"
    description: "Count of unique organizations with a completed meeting type note."
    type: count_distinct
    filters: [category_id: "8470bd7e-e1f6-4aba-96ab-c1d6cfb60eef", is_completed: "Yes"]
    sql: ${organization_id} ;;
    drill_fields: [org_details*]
  }

  measure: count_meetings_dr1 {
    group_label: "Leaderboard DR1 Measures"
    description: "Count of meetings type note. Due during filtered date range dr1."
    type: count
    filters: [category_id: "8470bd7e-e1f6-4aba-96ab-c1d6cfb60eef", is_due_date_filter_dr1: "Yes"]
    drill_fields: [object_details*]
  }

  measure: count_meetings {
    group_label: "Leaderboard Measures"
    description: "Count of meetings type note."
    type: count
    filters: [category_id: "8470bd7e-e1f6-4aba-96ab-c1d6cfb60eef"]
    drill_fields: [object_details*]
  }

  measure: count_meetings_completed_dr1 {
    group_label: "Leaderboard DR1 Measures"
    description: "Count of completed meetings type note. Due during filtered date range dr1."
    type: count
    filters: [category_id: "8470bd7e-e1f6-4aba-96ab-c1d6cfb60eef", is_due_date_filter_dr1: "Yes"]
    drill_fields: [object_details*]
  }

  measure: count_meetings_completed {
    group_label: "Leaderboard Measures"
    description: "Count of completed meetings type note."
    type: count
    filters: [category_id: "8470bd7e-e1f6-4aba-96ab-c1d6cfb60eef"]
    drill_fields: [object_details*]
  }

  measure: pct_meetings_completed_dr1 {
    group_label: "Leaderboard DR1 Measures"
    description: "Percent of completed meetings type note. Due during filtered date range dr1."
    type: number
    value_format_name: percent_0
    sql: (${count_meetings_completed_dr1}) / nullif(${count_meetings_dr1}, 0) ;;
    link: {label: "Percentage Details" url: "{{ count_meetings_dr1._link }}"}
  }

  measure: pct_meetings_completed {
    group_label: "Leaderboard Measures"
    description: "Percent of completed meetings type note."
    type: number
    value_format_name: percent_0
    sql: (${count_meetings_completed}) / nullif(${count_meetings}, 0) ;;
    link: {label: "Percentage Details" url: "{{ count_meetings._link }}"}
  }

  measure: count_unique_orgs_business_reviews_dr1 {
    group_label: "Leaderboard DR1 Measures"
    description: "Count of unique organizations with a completed business review type note. Due during filtered date range dr1."
    type: count_distinct
    filters: [category_id: "be11fc40-1645-48a9-bea9-97faab6980be", is_completed: "Yes", is_due_date_filter_dr1: "Yes", is_qbr_declined: "No"]
    sql: ${organization_id} ;;
    drill_fields: [org_details*]
  }

  measure: count_unique_orgs_business_reviews {
    group_label: "Leaderboard Measures"
    description: "Count of unique organizations with a completed business review type note."
    type: count_distinct
    filters: [category_id: "be11fc40-1645-48a9-bea9-97faab6980be", is_completed: "Yes", is_qbr_declined: "No"]
    sql: ${organization_id} ;;
    drill_fields: [org_details*]
  }

  measure: count_business_reviews_dr1 {
    group_label: "Leaderboard DR1 Measures"
    description: "Count of business reviews type note. Due during filtered date range dr1."
    type: count
    filters: [category_id: "be11fc40-1645-48a9-bea9-97faab6980be", is_due_date_filter_dr1: "Yes", is_qbr_declined: "No"]
    drill_fields: [object_details*]
  }

  measure: count_business_reviews {
    group_label: "Leaderboard Measures"
    description: "Count of business reviews type note."
    type: count
    filters: [category_id: "be11fc40-1645-48a9-bea9-97faab6980be", is_qbr_declined: "No"]
    drill_fields: [object_details*]
  }

  measure: count_business_reviews_completed_dr1 {
    group_label: "Leaderboard DR1 Measures"
    description: "Count of completed business reviews type note. Due during filtered date range dr1."
    type: count
    filters: [category_id: "be11fc40-1645-48a9-bea9-97faab6980be", is_completed: "Yes", is_due_date_filter_dr1: "Yes", is_qbr_declined: "No"]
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

  measure: pct_business_reviews_completed_dr1 {
    group_label: "Leaderboard DR1 Measures"
    description: "Percent of business reviews type note. Due during filtered date range dr1."
    type: number
    value_format_name: percent_0
    sql: (${count_business_reviews_completed_dr1}) / nullif(${count_business_reviews_dr1}, 0) ;;
    link: {label: "Percentage Details" url: "{{ count_business_reviews_dr1._link }}"}
  }

  measure: pct_business_reviews_completed {
    group_label: "Leaderboard Measures"
    description: "Percent of business reviews type note."
    type: number
    value_format_name: percent_0
    sql: (${count_business_reviews_completed}) / nullif(${count_business_reviews}, 0) ;;
    link: {label: "Percentage Details" url: "{{ count_business_reviews._link }}"}
  }

  measure: count_csql_partner_migration_dr1{
    group_label: "Leaderboard DR1 Measures"
    label: "Count CSQL Partner Migration Dr1"
    description: "Count of partner transitions type note. Due during filtered date range dr1."
    type: count
    filters: [category_id: "d5b3d7fc-6fa3-488e-b365-aa9cae1e4e85", is_due_date_filter_dr1: "Yes"]
    drill_fields: [object_details*]
  }

  measure: count_csql_partner_migration {
    group_label: "Leaderboard Measures"
    label: "Count CSQL Partner Migration"
    description: "Count of partner transitions type note."
    type: count
    filters: [category_id: "d5b3d7fc-6fa3-488e-b365-aa9cae1e4e85"]
    drill_fields: [object_details*]
  }

  measure: count_csql_partner_migration_completed_dr1{
    group_label: "Leaderboard DR1 Measures"
    label: "Count CSQL Partner Migration Completed Dr1"
    description: "Count of completed partner transitions type note. Due during filtered date range dr1."
    type: count
    filters: [category_id: "d5b3d7fc-6fa3-488e-b365-aa9cae1e4e85", is_completed: "Yes", is_due_date_filter_dr1: "Yes"]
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

  measure: pct_csql_partner_migration_completed_dr1{
    group_label: "Leaderboard DR1 Measures"
    description: "Percent of completed partner transitions type note. Due during filtered date range dr1."
    label: "Pct CSQL Partner Migration Completed Dr1"
    type: number
    value_format_name: percent_0
    sql: (${count_csql_partner_migration_completed_dr1}) / nullif(${count_csql_partner_migration_dr1}, 0) ;;
    # filters: [category_id: "d5b3d7fc-6fa3-488e-b365-aa9cae1e4e85"]
    link: {label: "Percentage Details" url: "{{ count_csql_partner_migration_dr1._link }}"}
  }

  measure: pct_csql_partner_migration_completed {
    group_label: "Leaderboard Measures"
    description: "Percent of completed partner transitions type note."
    label: "Pct CSQL Partner Migration Completed"
    type: number
    value_format_name: percent_0
    sql: (${count_csql_partner_migration_completed}) / nullif(${count_csql_partner_migration}, 0) ;;
    # filters: [category_id: "d5b3d7fc-6fa3-488e-b365-aa9cae1e4e85"]
    link: {label: "Percentage Details" url: "{{ count_csql_partner_migration._link }}"}
  }

  measure: count_csql_dr1 {
    group_label: "Leaderboard DR1 Measures"
    label: "Count CSQL Dr1"
    description: "Count of expansion growth and led expansion type notes. Due during filtered date range dr1."
    type: count
    filters: [category_id: "bb1848a5-8c8c-4055-a150-9c9c5a44195b, e9767656-c5ed-4375-8c7c-4d4297770942", is_due_date_filter_dr1: "Yes"]
    drill_fields: [object_details*, stage]
  }

  measure: count_csql {
    group_label: "Leaderboard Measures"
    label: "Count CSQL"
    description: "Count of expansion growth and led expansion type notes."
    type: count
    filters: [category_id: "bb1848a5-8c8c-4055-a150-9c9c5a44195b, e9767656-c5ed-4375-8c7c-4d4297770942"]
    drill_fields: [object_details*, stage]
  }

  measure: count_csql_won_dr1 {
    group_label: "Leaderboard DR1 Measures"
    label: "Count CSQL Won Dr1"
    description: "Count of CSQL notes with stage equal to Closed Won. Due during filtered date range dr1."
    type: count
    filters: [category_id: "bb1848a5-8c8c-4055-a150-9c9c5a44195b, e9767656-c5ed-4375-8c7c-4d4297770942", stage: "Closed Won", is_due_date_filter_dr1: "Yes"]
    drill_fields: [object_details*, stage]
  }

  measure: count_csql_won {
    group_label: "Leaderboard Measures"
    label: "Count CSQL Won"
    description: "Count of CSQL notes with stage equal to Closed Won."
    type: count
    filters: [category_id: "bb1848a5-8c8c-4055-a150-9c9c5a44195b, e9767656-c5ed-4375-8c7c-4d4297770942", stage: "Closed Won"]
    drill_fields: [object_details*, stage]
  }

  measure: pct_csql_won_dr1 {
    group_label: "Leaderboard DR1 Measures"
    description: "Percent of CSQL notes with a stage of Closed Won. Due during filtered date range dr1."
    label: "Pct CSQL Won Dr1"
    type: number
    value_format_name: percent_0
    sql: (${count_csql_won_dr1}) / nullif(${count_csql_dr1}, 0) ;;
    link: {label: "Percentage Details" url: "{{ count_csql_dr1._link }}"}
  }

  measure: pct_csql_won {
    group_label: "Leaderboard Measures"
    description: "Percent of CSQL notes with a stage of Closed Won."
    label: "Pct CSQL Won"
    type: number
    value_format_name: percent_0
    sql: (${count_csql_won}) / nullif(${count_csql}, 0) ;;
    link: {label: "Percentage Details" url: "{{ count_csql._link }}"}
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

  measure: count_csql_completed_dr1 {
    group_label: "Leaderboard DR1 Measures"
    label: "Count CSQL Completed Dr1"
    description: "Count of completed expansion growth and led expansion type notes. Due during filtered date range dr1."
    type: count
    filters: [category_id: "bb1848a5-8c8c-4055-a150-9c9c5a44195b, e9767656-c5ed-4375-8c7c-4d4297770942", is_completed: "Yes", is_due_date_filter_dr1: "Yes"]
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

  measure: pct_csql_completed_dr1 {
    group_label: "Leaderboard DR1 Measures"
    description: "Percent of completed expansion growth and led expansion type notes. Due during filtered date range dr1."
    label: "Pct CSQL Completed Dr1"
    type: number
    value_format_name: percent_0
    sql: (${count_csql_completed_dr1}) / nullif(${count_csql_dr1}, 0) ;;
    link: {label: "Percentage Details" url: "{{ count_csql_dr1._link }}"}
  }

  measure: pct_csql_completed {
    group_label: "Leaderboard Measures"
    description: "Percent of completed expansion growth and led expansion type notes."
    label: "Pct CSQL Completed"
    type: number
    value_format_name: percent_0
    sql: (${count_csql_completed}) / nullif(${count_csql}, 0) ;;
    link: {label: "Percentage Details" url: "{{ count_csql._link }}"}
  }

  measure: count_notes_completed_dr1 {
    group_label: "Leaderboard DR1 Measures"
    description: "Count of notes that have a completed date recorded. Excluding meetings, CSQL, and business reviews. Due during filtered date range dr1."
    type: count
    filters: [is_completed: "Yes", type: "note", category_id: "-8470bd7e-e1f6-4aba-96ab-c1d6cfb60eef, -be11fc40-1645-48a9-bea9-97faab6980be, -bb1848a5-8c8c-4055-a150-9c9c5a44195b, -e9767656-c5ed-4375-8c7c-4d4297770942", is_due_date_filter_dr1: "Yes"]
    drill_fields: [object_details*]
  }

  measure: count_notes_completed {
    group_label: "Leaderboard Measures"
    description: "Count of notes that have a completed date recorded. Excluding meetings, CSQL, and business reviews."
    type: count
    filters: [is_completed: "Yes", type: "note", category_id: "-8470bd7e-e1f6-4aba-96ab-c1d6cfb60eef, -be11fc40-1645-48a9-bea9-97faab6980be, -bb1848a5-8c8c-4055-a150-9c9c5a44195b, -e9767656-c5ed-4375-8c7c-4d4297770942"]
    drill_fields: [object_details*]
  }

  measure: pct_notes_completed_dr1 {
    group_label: "Leaderboard DR1 Measures"
    description: "Percent of notes that have a completed date recorded. Excluding meetings, CSQL, and business reviews. Due during filtered date range dr1."
    type: number
    value_format_name: percent_0
    sql: (${count_notes_completed_dr1}) / nullif(${count_notes_dr1}, 0) ;;
    link: {label: "Percentage Details" url: "{{ count_notes_dr1._link }}"}
  }

  measure: pct_notes_completed {
    group_label: "Leaderboard Measures"
    description: "Percent of notes that have a completed date recorded. Excluding meetings, CSQL, and business reviews."
    type: number
    value_format_name: percent_0
    sql: (${count_notes_completed}) / nullif(${count_notes}, 0) ;;
    link: {label: "Percentage Details" url: "{{ count_notes._link }}"}
  }

  measure: count_notes_dr1 {
    group_label: "Leaderboard DR1 Measures"
    description: "Count of objects type note. Excluding meetings, CSQL, and business reviews. Due during filtered date range dr1."
    type: count
    filters: [type: "note", category_id: "-8470bd7e-e1f6-4aba-96ab-c1d6cfb60eef, -be11fc40-1645-48a9-bea9-97faab6980be, -bb1848a5-8c8c-4055-a150-9c9c5a44195b, -e9767656-c5ed-4375-8c7c-4d4297770942", is_due_date_filter_dr1: "Yes"]
    drill_fields: [object_details*]
  }

  measure: count_notes {
    group_label: "Leaderboard Measures"
    description: "Count of objects type note. Excluding meetings, CSQL, and business reviews."
    type: count
    filters: [type: "note", category_id: "-8470bd7e-e1f6-4aba-96ab-c1d6cfb60eef, -be11fc40-1645-48a9-bea9-97faab6980be, -bb1848a5-8c8c-4055-a150-9c9c5a44195b, -e9767656-c5ed-4375-8c7c-4d4297770942"]
    drill_fields: [object_details*]
  }

  measure: count_tasks_completed_dr1 {
    group_label: "Leaderboard DR1 Measures"
    description: "Count of tasks that have a completed date recorded. Created during filtered date range dr1."
    type: count
    filters: [is_completed: "Yes", type: "task", is_created_date_filter_dr1: "Yes"]
    drill_fields: [object_details*]
  }

  measure: count_tasks_completed {
    group_label: "Leaderboard Measures"
    description: "Count of tasks that have a completed date recorded."
    type: count
    filters: [is_completed: "Yes", type: "task"]
    drill_fields: [object_details*]
  }

  measure: count_tasks_incomplete_dr1 {
    group_label: "Leaderboard DR1 Measures"
    description: "Count of tasks that are not completed. Created during filtered date range dr1."
    type: count
    filters: [is_completed: "No", type: "task", is_created_date_filter_dr1: "Yes"]
    drill_fields: [object_details*]
  }

  measure: count_tasks_incomplete {
    group_label: "Leaderboard Measures"
    description: "Count of tasks that are not completed."
    type: count
    filters: [is_completed: "No", type: "task"]
    drill_fields: [object_details*]
  }

  measure: pct_tasks_completed_dr1 {
    group_label: "Leaderboard DR1 Measures"
    description: "Percent of tasks that have a completed date recorded. Created during filtered date range dr1."
    type: number
    value_format_name: percent_0
    sql: (${count_tasks_completed_dr1}) / nullif(${count_tasks_dr1}, 0) ;;
    # filters: [type: "task"]
    link: {label: "Percentage Details" url: "{{ count_tasks_dr1._link }}&f[vitally_objects.object_type]=\"task\""}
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

  measure: count_tasks_dr1 {
    group_label: "Leaderboard DR1 Measures"
    description: "Count of objects type task. Created during filtered date range dr1."
    type: count
    filters: [type: "task", is_created_date_filter_dr1: "Yes"]
    drill_fields: [object_details*]
  }

  measure: count_tasks {
    group_label: "Leaderboard Measures"
    description: "Count of objects type task."
    type: count
    filters: [type: "task"]
    drill_fields: [object_details*]
  }

  measure: count_overdue_tasks_dr1 {
    group_label: "Leaderboard DR1 Measures"
    description: "Count of incomplete tasks that are past their due date. Created during filtered date range dr1."
    type: count
    filters: [type: "task", is_overdue: "Yes", is_created_date_filter_dr1: "Yes"]
    drill_fields: [object_details*]
  }

  measure: count_overdue_tasks {
    group_label: "Leaderboard Measures"
    description: "Count of incomplete tasks that are past their due date."
    type: count
    filters: [type: "task", is_overdue: "Yes"]
    drill_fields: [object_details*]
  }

  measure: pct_overdue_tasks_dr1 {
    group_label: "Leaderboard DR1 Measures"
    description: "Percent of incomplete tasks that are past their due date. Created during filtered date range dr1."
    type: number
    value_format_name: percent_0
    sql:  (${count_overdue_tasks_dr1}) / nullif(${count_tasks_dr1}, 0) ;;
    # filters: [type: "task"]
    link: {label: "Percentage Details" url: "{{ dummy_overdue_task_details_dr1._link }}"}
  }

  measure: pct_overdue_tasks {
    group_label: "Leaderboard Measures"
    description: "Percent of incomplete tasks that are past their due date."
    type: number
    value_format_name: percent_0
    sql:  (${count_overdue_tasks}) / nullif(${count_tasks}, 0) ;;
    # filters: [type: "task"]
    link: {label: "Percentage Details" url: "{{ dummy_overdue_task_details._link }}"}
  }

  measure: dummy_overdue_task_details_dr1 {
    hidden: yes
    type: sum
    sql: 1 ;;
    filters: [type: "task", is_created_date_filter_dr1: "Yes"]
    # apply filtering on dummy task with drill options - issue with filtering drill on measure type number
    drill_fields: [object_details*, is_overdue]
  }

  measure: dummy_overdue_task_details {
    hidden: yes
    type: sum
    sql: 1 ;;
    filters: [type: "task"]
    # apply filtering on dummy task with drill options - issue with filtering drill on measure type number
    drill_fields: [object_details*, is_overdue]
  }

  measure: count_esc_operations_feedback_dr1 {
    group_label: "Leaderboard DR1 Measures"
    description: "Count of operational feedback notes. Due during filtered date range dr1."
    type: count
    filters: [category_id: "ae2443f2-fcb0-4480-a0d5-fe872d5537a6", is_due_date_filter_dr1: "Yes"]
    drill_fields: [object_details*]
  }

  measure: count_esc_operations_feedback {
    group_label: "Leaderboard Measures"
    description: "Count of operational feedback notes."
    type: count
    filters: [category_id: "ae2443f2-fcb0-4480-a0d5-fe872d5537a6"]
    drill_fields: [object_details*]
  }

  measure: count_esc_product_feedback_dr1 {
    group_label: "Leaderboard DR1 Measures"
    description: "Count of product feedback notes. Due during filtered date range dr1."
    type: count
    filters: [category_id: "b7bfdd05-2832-4a8b-830b-311eb7f4ab37", is_due_date_filter_dr1: "Yes"]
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
      last_outbound_message_date,
      last_inbound_message_date,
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
