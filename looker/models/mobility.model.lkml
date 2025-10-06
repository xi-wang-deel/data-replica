connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/mobility/*/*/*.view.lkml"


# Specific other schemas includes, order alphabetically

include: "/looker/views/contracts/eor/*/*dim_eor_contracts.view.lkml"


include: "/looker/views/core/*/*dim_organization.view.lkml"
include: "/looker/views/core/*/*dim_profile.view.lkml"
include: "/looker/views/core/*/*fact_all_product_feedback.view.lkml"
include: "/looker/views/core/invoices/*/*fact_invoices.view.lkml"
include: "/looker/views/core/invoices/*/*dim_child_invoices.view.lkml"
include: "/looker/views/core/*/*dim_contracts.view.lkml"
include: "/looker/views/core/*/*dim_team.view.lkml"
include: "/looker/views/onboarding/*/*metrics_onboarding__product_org_daily.view.lkml"
include: "/looker/views/core/*/*dim_organization_settings.view.lkml"
include: "/looker/views/core/utilities/*/*dim_country.view.lkml"

include: "/looker/views/deel_growth/salesforce/*/*salesforce_accounts.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*salesforce_users.view.lkml"

include: "/looker/views/mobility/form_builder/*/*fact_form_builder_answers.view.lkml"
include: "/looker/views/mobility/form_builder/*/*fact_form_builder_forms.view.lkml"
include: "/looker/views/mobility/form_builder/*/*fact_form_builder_submissions.view.lkml"
include: "/looker/views/mobility/legalpad/*/*legalpad_salesforce_model.view.lkml"


include: "/looker/views/ops/jira/*/*fact_jira_issues.view.lkml"
include: "/looker/views/ops/zendesk/*/*.view.lkml"


include: "/looker/views/reporting/product/mobility/*/*rpt_mobility_invoicing_by_type.view.lkml"
include: "/looker/views/reporting/product/mobility/*/*rpt_tickets_over_time_by_type.view.lkml"
include: "/looker/views/reporting/product/mobility/*/*rpt_mobility_customer_h1b_activity.view.lkml"
include: "/looker/views/reporting/product/mobility/*/*rpt_mobility_report_type_charges.view.lkml"
include: "/looker/views/reporting/product/mobility/*/*rpt_mobility_linked_cases_groups.view.lkml"

include: "/looker/views/revenue/*/*revenues.view.lkml"
include: "/looker/views/revenue/*/*dim_revenue_stream.view.lkml"



################
#---EXPLORES---#
################

explore: legalpad_visa_cases {
  label: "Legalpad Mobility Cases"
  view_label: "Legalpad Mobility Cases"
  join: legalpad_visa_beneficiaries {
    from: legalpad_visa_beneficiaries
    type: left_outer
    relationship: many_to_one
    sql_on: ${legalpad_visa_cases.beneficiary_id} = ${legalpad_visa_beneficiaries.beneficiary_id} ;;
  }

  join: legalpad_visa_submissions {
    from: legalpad_visa_submissions
    type: left_outer
    relationship: one_to_many
    sql_on: ${legalpad_visa_cases.sf_case_id} = ${legalpad_visa_submissions.sf_case_id} ;;
  }

  join: legalpad_case_revenue {
    from: legalpad_case_revenue
    type: left_outer
    relationship: one_to_many
    sql_on: ${legalpad_visa_cases.sf_case_id} = ${legalpad_case_revenue.sf_case_id} ;;
  }

  join: legalpad_salesforce_pricebook {
    from: legalpad_salesforce_pricebook
    type: left_outer
    relationship: one_to_many
    sql_on: ${legalpad_visa_cases.primary_product_type} = ${legalpad_salesforce_pricebook.product_2_id} ;;
  }

  join: legalpad_salesforce_model {
    from: legalpad_salesforce_model
    type: left_outer
    relationship: many_to_one
    sql_on: ${legalpad_visa_cases.opportunity_id} = ${legalpad_salesforce_model.opportunity_id} ;;
  }

  join: legalpad_visa_field_history {
    from: legalpad_visa_field_history
    view_label: "Case Field History"
    type: left_outer
    relationship: one_to_many
    sql_on: ${legalpad_visa_cases.sf_case_id} = ${legalpad_visa_field_history.sf_case_id} ;;
  }

  join: legalpad_opportunities_with_product_line_items {
    from: legalpad_opportunities_with_product_line_items
    type: left_outer
    relationship: one_to_many
    sql_on: ${legalpad_salesforce_model.opportunity_id} = ${legalpad_opportunities_with_product_line_items.opportunity_id} ;;
  }

  join: legalpad_salesforce_users {
    from: legalpad_salesforce_users
    type: left_outer
    relationship: many_to_many
    sql_on: ${legalpad_salesforce_model.opp_owner_id} = ${legalpad_salesforce_users.user_id} ;;
  }

  join: legalpad_salesforce_opportunity_contact_roles {
    from: legalpad_salesforce_opportunity_contact_roles
    type: left_outer
    relationship: many_to_many
    sql_on: ${legalpad_salesforce_opportunity_contact_roles.opportunity_id} = ${legalpad_salesforce_model.opportunity_id}  ;;
  }

  join: legalpad_salesforce_contacts {
    from: legalpad_salesforce_contacts
    type: left_outer
    relationship: many_to_many
    sql_on: ${legalpad_salesforce_contacts.contact_id} = ${legalpad_salesforce_opportunity_contact_roles.contact_id} ;;
  }
}

explore: legalpad_product_full_user_questionnaires {
  label: "Legalpad Product Cases"
  join: legalpad_product_questionnaire_comments {
    from: legalpad_product_questionnaire_comments
    type: left_outer
    relationship: one_to_many
    sql_on: ${legalpad_product_full_user_questionnaires.answer_id} = ${legalpad_product_questionnaire_comments.answer_id} ;;
  }

  join: legalpad_product_cases {
    from: legalpad_product_cases
    type: left_outer
    relationship: many_to_one
    sql_on: ${legalpad_product_full_user_questionnaires.questionnaire_id} = ${legalpad_product_cases.questionnaire_id} ;;
  }

  join: google_drive_directories {
    from: legalpad_product_google_drive_directories
    type: left_outer
    relationship: one_to_many
    sql_on: ${legalpad_product_cases.case_id} = concat('LP-', ${google_drive_directories.case_id}) ;;
  }

}


explore:  deel_mobility_visa_applicants {
  from: dim_contracts
  label: "Mobility Teams Explore"
  view_label: "MBP Contracts"

  ######## Supporting Tables #########

  join: dim_organization {
    from: dim_organization
    view_label: "SP Organization"

    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_mobility_visa_applicants.organization_id} = ${dim_organization.id};;
  }

  join: dim_organization_settings {
    from: dim_organization_settings
    view_label: "SP Organization Settings"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization_settings.organization_id} = ${dim_organization.id};;
  }

  join: salesforce_accounts {
    view_label: "SP Salesforce Accounts"
    type:  left_outer
    relationship: one_to_one
    sql_on:  ${dim_organization.account_id} = ${salesforce_accounts.account_id};;
  }

  join: mobility_consultant {
    from:  salesforce_users
    view_label: "SP Salesforce Mobility Consultant"
    type:  left_outer
    relationship: one_to_many
    sql_on: ${salesforce_accounts.account_mobility_solutions_consultant_id} = ${mobility_consultant.user_id};;
  }

  join: zendesk_requester {
    view_label: "SP Applicant Zendesk Requester"
    type: left_outer
    from: users
    relationship: many_to_many
    sql_on: ${cases.applicant_email} = ${zendesk_requester.email} ;;
  }

  join: tickets {
    view_label: "SP Applicant Zendesk Support Tickets"
    type:  left_outer
    relationship: one_to_many
    sql_on:  ${zendesk_requester.id} = ${tickets.requester_id} and ${tickets.status} not in ('closed', 'solved') and ${tickets.form_name} = 'Immigration Experience';;
    fields: [id, subject, description, via_channel, created_date, status]
  }

  ######## Mobility #########

  join: applicant_profile {
    from: dim_profile
    view_label: "SP Profile"
    type: full_outer
    relationship: one_to_one
    sql_on: ${deel_mobility_visa_applicants.worker_profile_id} = ${applicant_profile.profile_id} ;;
  }

  join: subscriptions {
    from: fact_mobility_subscriptions
    view_label: "MBP Subscriptions"
    type: left_outer
    relationship: one_to_one
    sql_on: ${deel_mobility_visa_applicants.contract_oid} = ${subscriptions.contract_oid};;
  }

  join: wait_list_requests {
    from: fact_mobility_wait_list_requests
    view_label: "MBP Wait List Requests"
    type: left_outer
    relationship: one_to_many
    sql_on: ${applicant_profile.profile_id} = ${wait_list_requests.requestor_profile_id} ;;
  }

  join: cases {
    from: fact_mobility_cases
    view_label: "MBP Cases"
    type: full_outer
    relationship: one_to_many
    sql_on: ${deel_mobility_visa_applicants.contract_oid} = ${cases.contract_oid};;
  }

  join: cases_country {
    from: dim_country
    view_label: "SP Cases Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${cases.country} = ${cases_country.alpha_2};;
  }

  join: cases_tags {
    from: fact_mobility_case_tags
    view_label: "MBP Case Tags"
    type: left_outer
    relationship: one_to_many
    sql_on: ${cases.case_id} = ${cases_tags.case_id};;
  }

  join: case_dates {
    from: fact_mobility_case_dates
    view_label: "MBP Case Dates"
    type: left_outer
    relationship: one_to_many
    sql_on: ${cases.case_id} = ${case_dates.case_id};;
  }

  join: case_teams {
    from: fact_mobility_case_agents
    view_label: "MBP Case Teams"
    type: left_outer
    relationship: one_to_many
    sql_on: ${cases.case_id} = ${case_teams.case_id};;
  }

  join: case_agents {
    from: fact_mobility_agents
    view_label: "MBP Case Agents"
    type: left_outer
    relationship: many_to_one
    sql_on: ${case_teams.agent_id} = ${case_agents.agent_id};;
  }

  join: mobility_vendor_cases {
    from: fact_mobility_vendor_cases
    view_label: "MBP Vendor Cases"
    type: left_outer
    relationship: one_to_one
    sql_on: ${cases.case_id} = ${mobility_vendor_cases.case_id};;
  }

  join: mobility_vendors {
    from: fact_mobility_vendors
    view_label: "MBP Vendor Portal"
    type: full_outer
    relationship: many_to_one
    sql_on: ${mobility_vendor_cases.vendor_id} = ${mobility_vendors.vendor_id};;
  }

  join: linked_cases {
    from: fact_mobility_cases
    view_label: "MBP Linked Cases"
    type: left_outer
    relationship: many_to_many
    sql_on: ${cases.group_id} = ${linked_cases.group_id};;
    fields: [linked_cases.case_id, linked_cases.case_type_name, linked_cases.status]
  }

  join: processes {
    from: fact_mobility_processes
    view_label: "MBP Processes"
    type: left_outer
    relationship: one_to_many
    sql_on: ${cases.case_id} = ${processes.case_id};;
  }

  join: feature_adoption {
    from: fact_mobility_feature_adoption
    view_label: "MBP Feature Adoption"
    type: left_outer
    relationship: one_to_many
    sql_on: ${feature_adoption.process_id} = ${processes.process_id};;
  }

  join: feature_adoption_profiles {
    from: fact_mobility_feature_adoption_profiles
    view_label: "MBP Feature Adoption Agents"
    type: left_outer
    relationship: one_to_many
    sql_on: ${feature_adoption.process_id} = ${feature_adoption_profiles.process_id}
            and ${feature_adoption.reporting_date} = ${feature_adoption_profiles.reporting_date}
            and ${feature_adoption.event_name} = ${feature_adoption_profiles.event_name};;
  }

  join: shipped_cases {
    from: fact_mobility_shipped_cases
    view_label: "MBP Shipped Cases"
    type: left_outer
    relationship: one_to_many
    sql_on: ${cases.case_id} = ${shipped_cases.case_id};;
  }

  join: process_petitions {
    from: fact_mobility_process_petitions
    view_label: "MBP Process Petitions"
    type: left_outer
    relationship: one_to_many
    sql_on: ${processes.process_id} = ${process_petitions.process_id};;
  }

  join: process_agents {
    from: fact_mobility_agents
    view_label: "MBP Process Agents"
    type: full_outer
    relationship: many_to_one
    sql_on: ${processes.agent_profile_uuid} = ${process_agents.public_profile_id};;
  }

  join: process_stage_duration {
    from: fact_mobility_process_stage_duration
    view_label: "MBP Process Stages"
    type: left_outer
    relationship: one_to_many
    sql_on: ${processes.process_id} = ${process_stage_duration.process_id};;
  }

  join: process_stages {
    from: fact_mobility_process_stages
    view_label: "MBP Process Stages Aggregate"
    type: left_outer
    relationship: many_to_one
    sql_on: ${process_stage_duration.process_id} = ${process_stages.process_id} and ${process_stage_duration.process_status_name} = ${process_stages.process_status_name} ;;
  }

  join: process_quotes {
    from: fact_mobility_process_quotes
    view_label: "MBP Process Quotes"
    type: left_outer
    relationship: one_to_many
    sql_on: ${processes.process_id} = ${process_quotes.process_id};;
  }

  join: process_quote_items {
    from: fact_mobility_process_quote_items
    view_label: "MBP Process Quotes Items"
    type: left_outer
    relationship: one_to_many
    sql_on: ${process_quotes.quote_id} = ${process_quote_items.quote_id};;
  }

  join: process_invoices {
    from: dim_child_invoices
    view_label: "MBP Process Invoices"
    type: left_outer
    relationship: one_to_one
    sql_on: ${process_quotes.invoice_id} = ${process_invoices.invoice_id} ;;
    fields: [process_invoices.amount_usd, process_invoices.sum_amount_usd, process_invoices.description, process_invoices.actual_amount_paid, process_invoices.admin_dash_link, process_invoices.status, process_invoices.is_paid]
  }

  join: process_document_submissions {
    from: fact_mobility_process_document_submissions
    view_label: "MBP Process Document Submissions"
    type: left_outer
    relationship: one_to_many
    sql_on: ${processes.process_id} = ${process_document_submissions.process_id};;
  }

  join: process_notes {
    from: fact_mobility_notes
    view_label: "MBP Process Notes"
    type: left_outer
    relationship: one_to_many
    sql_on: ${processes.process_id} = ${process_notes.process_id};;
  }

  join: payment_plans {
    from: fact_mobility_payment_plans
    view_label: "MBP Payment Plans"
    type: left_outer
    relationship: one_to_many
    sql_on: ${process_quotes.quote_id} = ${payment_plans.process_quote_id};;
  }

  join: mobility_actions {
    from: fact_mobility_actions
    view_label: "MBP Actions"
    type: left_outer
    relationship: one_to_many
    sql_on: ${processes.process_id} = ${mobility_actions.process_id};;
  }

  join: file_exports {
    from: fact_mobility_file_exports
    view_label: "MBP File Exports"
    type: left_outer
    relationship: one_to_many
    sql_on: ${processes.process_id} = ${file_exports.process_id};;
  }

  join: ai_document_reviews {
    from: fact_mobility_ai_document_reviews
    view_label: "MBP AI Document Reviews"
    type: full_outer
    relationship: one_to_many
    sql_on: ${ai_document_reviews.document_id} = ${process_document_submissions.document_id};;
  }

  join: immigration_wallets {
    from: fact_mobility_immigration_wallets
    view_label: "MBP Immigration Wallets"
    type: full_outer
    relationship: one_to_many
    sql_on: ${cases.case_id} = ${immigration_wallets.case_id};;
  }

  join: linked_cases_groups {
    from: rpt_mobility_linked_cases_groups
    view_label: "MBP Cases Linked Groups"
    type: full_outer
    relationship: one_to_many
    sql_on: ${cases.group_id} = ${linked_cases_groups.group_id};;
  }

  join: document_types {
    from: dim_mobility_document_types
    view_label: "MBP Visa Types"
    type: full_outer
    relationship: many_to_one
    sql_on: ${cases.document_type_id} = ${document_types.document_type_id};;
  }

  join: mobility_invoicing_by_type {
    from: rpt_mobility_invoicing_by_type
    view_label: "MBP Invoicing by Type"
    type: full_outer
    relationship: one_to_one
    sql_on: ${process_quotes.invoice_id} = ${mobility_invoicing_by_type.invoice_id} ;;
  }

  join: all_mobility_tickets {
    from: mobility_tickets_over_time_by_type
    view_label: "MBP All Mobility Tickets Including Jira"
    type: full_outer
    relationship: one_to_many
    sql_on: ${deel_mobility_visa_applicants.contract_id} = ${all_mobility_tickets.contract_id};;
  }

  join: fact_jira_issues {
    view_label: "SP Jira Issues"
    type: left_outer
    relationship: one_to_one
    sql_on: ${all_mobility_tickets.id}::varchar = ${fact_jira_issues.issue_id}::varchar ;;
    sql_where: ${all_mobility_tickets.type} = 'jira';;
    fields: [fact_jira_issues.issue_id, fact_jira_issues.assignee_name, fact_jira_issues.issue_summary, fact_jira_issues.issue_type,
      fact_jira_issues.issue_description, fact_jira_issues.all_countries, fact_jira_issues.gm_country , fact_jira_issues.gm_contract_id ,
      fact_jira_issues.gm_request_type , fact_jira_issues.gm_request_subtype , fact_jira_issues.gm_visa_type_array , fact_jira_issues.created_at_date,
      fact_jira_issues.global_mobility_ticket_category, fact_jira_issues.project_key]
  }

  join: h1b_visa_activity {
    from: rpt_mobility_customer_h1b_activity
    view_label: "MBP H1B Visa Activity"
    type: full_outer
    relationship: one_to_many
    sql_on: ${dim_organization.organization_id} = ${h1b_visa_activity.organization_id};;
  }

  ######## Form Builder Connection #########

  join: process_forms {
    from: fact_mobility_process_form_requirements_submissions
    type: left_outer
    view_label: "MBP Process Form Requirements & Submissions"
    relationship: one_to_many
    sql_on: ${processes.process_id} = ${process_forms.process_id} ;;
  }

  join: form_builder_forms {
    from:  fact_form_builder_forms
    view_label: "FB Forms"
    type: left_outer
    relationship: many_to_one
    sql_on: ${form_builder_forms.form_id} = ${process_forms.form_id};;
  }

  join: form_builder_submissions {
    from: fact_form_builder_submissions
    view_label: "FB Form Submissions"
    type: left_outer
    relationship: one_to_many
    sql_on: ${process_forms.form_submission_id} = ${form_builder_submissions.form_submission_id} ;;
  }

  join: form_builder_answers {
    from:  fact_form_builder_answers
    view_label: "FB Form Answers"
    type: left_outer
    relationship: one_to_many
    sql_on: ${form_builder_answers.form_submission_id} = ${form_builder_submissions.form_submission_id} ;;
  }


}

explore: fact_form_builder_forms {
  label: "Form Builder"

  join: fact_form_builder_submissions {
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_form_builder_forms.form_id} = ${fact_form_builder_submissions.form_id} ;;
  }

  join: fact_form_builder_answers {
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_form_builder_answers.form_submission_id} = ${fact_form_builder_submissions.form_submission_id} ;;
  }

  join: fact_mobility_process_form_requirements_submissions {
    type: full_outer
    relationship: one_to_many
    sql_on: ${fact_form_builder_submissions.form_submission_id} = ${fact_mobility_process_form_requirements_submissions.form_submission_id}
      and ${fact_form_builder_forms.form_id} = ${fact_mobility_process_form_requirements_submissions.form_id} ;;
  }

  join: submitter_profile {
    from:  dim_profile
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_form_builder_submissions.creator_profile_public_id} = ${submitter_profile.profile_uuid} ;;
  }

  join: submitter_contract {
    from:  dim_contracts
    type: left_outer
    relationship: one_to_many
    sql_on: ${submitter_profile.profile_id} = ${submitter_contract.worker_profile_id} ;;
  }

}

explore: immigration_charges {
  from: rpt_mobility_report_type_charges
  label: "Immigration Charges"
  view_label: "Immigration Charges"

  join: dim_mobility_revenue_breakdown {
    view_label: "Immigration Revenue Breakdown"
    type: left_outer
    relationship: many_to_one
    sql_on: ${immigration_charges.invoice_id} = ${dim_mobility_revenue_breakdown.invoice_id} ;;
  }

  join: fact_mobility_cases {
    view_label: "Immigration Cases"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_mobility_revenue_breakdown.case_id} = ${fact_mobility_cases.case_id} ;;
  }

  join: fact_invoices {
    from: dim_child_invoices
    view_label: "Invoices"
    type: left_outer
    relationship: many_to_one
    sql_on: ${immigration_charges.invoice_id} = ${fact_invoices.invoice_id} ;;
  }

  join: team {
    from:  dim_team
    view_label: "Team"
    type: left_outer
    relationship: many_to_one
    sql_on: ${team.team_id} = ${fact_invoices.team_id} ;;
   }

  join: dim_contracts {
    view_label: "Contracts"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoices.contract_id} = ${dim_contracts.contract_id} ;;
  }

  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoices.organization_id} = ${dim_organization.organization_id} ;;
  }

  join: cases_tags {
    from: fact_mobility_case_tags
    view_label: "Immigration Case Tags"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_mobility_cases.case_id} = ${cases_tags.case_id};;
  }
}

explore: fact_all_product_feedback {}


# VALUE FORMATS

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}

named_value_format: negative_currency_value_format {
  value_format: "[<=1000000]$0.00,,\"M\";[<=1000]$0,\"K\";$0"
}

named_value_format: million_thousand_value_format {
  value_format: "[>=1000000]0.00,,\"M\";[>=1000]0,\"K\";0"
}

named_value_format: negative_million_thousand_value_format {
  value_format: "[<=1000000]0.00,,\"M\";[<=1000]0,\"K\";0"
}

named_value_format: duration_minutes {
  value_format: "0.0 \" min\""
}

named_value_format: duration_hours {
  value_format: "0.0 \" h\""
}

named_value_format: duration_days {
  value_format: "0.0 \" d\""
}

named_value_format: currency_value_format_2dec {
  value_format: "0.00%"
}
