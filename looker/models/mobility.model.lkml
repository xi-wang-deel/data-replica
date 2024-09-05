connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_admin/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_mobility/*.view.lkml"
include: "../views/dbt_mobility/base/*.view.lkml"
include: "../views/dbt_mobility/refined/*.view.lkml"
#include: "../views/dbt_product_legalpad/*.view.lkml"
include: "../views/dbt_sales_legalpad/*.view.lkml"
include: "../views/dbt_emails/*.view.lkml"
include: "../views/dbt_eor/*.view.lkml"
include: "../views/dbt_eor/*/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"
include: "../views/dbt_jira/*/*.view.lkml"
include: "../views/dbt_success/*.view.lkml"
include: "../views/dbt_success/*/*.view.lkml"
include: "../views/dbt_revenue/*.view.lkml"
include: "../views/dbt_deel_hr/*.view.lkml"
include: "../views/dbt_contracts/*/*.view.lkml"
include: "../views/dbt_core/*/*.view.lkml"
include: "../views/dbt_core/*/*.view.lkml"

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

}

explore: legalpad_case_revenue {
  label: "Legalpad Case Revenue per Employee"
  view_label: "Legalpad Case Revenue per Employee"
  join: legalpad_visa_cases {
    from: legalpad_visa_cases
    type: left_outer
    relationship: many_to_one
    sql_on: ${legalpad_visa_cases.beneficiary_id} = ${legalpad_case_revenue.sf_case_id} ;;
  }
}

explore: legalpad_visa_case_history {
  label: "Legalpad Visa Case History"
  view_label: "Legalpad Visa Case History"

  join: legalpad_visa_cases {
    from: legalpad_visa_cases
    type: left_outer
    relationship: many_to_one
    sql_on: ${legalpad_visa_cases.sf_case_id} = ${legalpad_visa_case_history.sf_case_id} ;;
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

  join: organization {
    from: dim_organization
    view_label: "SP Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_mobility_visa_applicants.organization_id} = ${organization.id};;
  }

  join: dim_organization_settings {
    from: dim_organization_settings
    view_label: "SP Organization Settings"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization_settings.organization_id} = ${organization.id};;
  }

  join: metrics_platform__product_org_daily {
    view_label: "SP Product Adoption"
    type:  full_outer
    relationship: one_to_many
    sql_on:  ${dim_organization.id} = ${metrics_platform__product_org_daily.organization_id};;
  }

  join: salesforce_model {
    view_label: "SP Salesforce Model"
    type:  left_outer
    relationship: one_to_many
    sql_on:  ${organization.account_id} = ${salesforce_model.account_id};;
  }

  join: applicant_profile {
    from: dim_profile
    view_label: "SP Profile"
    type: full_outer
    relationship: one_to_one
    sql_on: ${deel_mobility_visa_applicants.worker_profile_id} = ${applicant_profile.profile_id} ;;
  }

  ######## CHURN #########

  join: churn_and_retention{
    view_label: "CHURN Metrics Monthly"
    type: left_outer
    relationship: one_to_many
    sql_on: ${churn_and_retention.contract_id} = ${deel_mobility_visa_applicants.contract_id} ;;
  }


  ######## REVENUE #########

  join: revenues {
    view_label: "REV Contract Revenues"
    type: left_outer
    relationship: one_to_many
    sql_on: ${revenues.contract_id} = ${deel_mobility_visa_applicants.contract_id} ;;
  }

  join: revenue_stream {
    view_label: "REV Contract Revenue Streams"
    from: dim_revenue_stream
    type: full_outer
    relationship: many_to_one
    sql_on: ${revenues.revenue_stream_id} = ${revenue_stream.revenue_stream_id} ;;
  }

  join: fact_eor_revenues {
    view_label: "REV EOR Contract Revenues"
    type: full_outer
    relationship: one_to_many
    sql_on: ${fact_eor_revenues.contract_id} = ${deel_mobility_visa_applicants.contract_id} ;;
  }

  join: deel_vs_legalpad_revenue {
    view_label: "REV Deel vs Legalpad Accounting"
    from: rpt_mobility_deel_vs_legalpad_revenue
    type: full_outer
    relationship: many_to_many
    sql_on: ${revenues.ref_id}::varchar = ${deel_vs_legalpad_revenue.transaction_id}::varchar ;;
  }

  ######## Mobility #########

  join: visa_applicants {
    from: deel_mobility_visa_applicants
    view_label: "MBP Visa Applicants"
    type: left_outer
    relationship: one_to_one
    sql_on: ${visa_applicants.profile_id} = ${applicant_profile.profile_id};;
  }

  join: subscriptions {
    from: deel_mobility_subscriptions
    view_label: "MBP Subscriptions"
    type: left_outer
    relationship: one_to_one
    sql_on: ${deel_mobility_visa_applicants.contract_oid} = ${subscriptions.contract_oid};;
  }

  join: cases {
    from: deel_mobility_cases
    view_label: "MBP Cases"
    type: full_outer
    relationship: one_to_many
    sql_on: ${deel_mobility_visa_applicants.contract_oid} = ${cases.contract_oid};;
  }

  join: wait_list_requests {
    from: deel_mobility_wait_list_requests
    view_label: "MBP Wait List Requests"
    type: left_outer
    relationship: one_to_many
    sql_on: ${applicant_profile.profile_id} = ${wait_list_requests.requestor_profile_id} ;;
  }

  join: cases_country {
    from: dim_country
    view_label: "SP Cases Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${cases.country} = ${cases_country.alpha_2};;
  }

  join: processes {
    from: deel_mobility_processes
    view_label: "MBP Processes"
    type: full_outer
    relationship: one_to_many
    sql_on: ${cases.case_id} = ${processes.case_id};;
  }

  join: process_stage_duration {
    from: deel_mobility_process_stage_duration
    view_label: "MBP Process Stage Duration"
    type: left_outer
    relationship: one_to_many
    sql_on: ${processes.process_id} = ${process_stage_duration.process_id};;
  }

  join: process_quotes {
    from: deel_mobility_process_quotes
    view_label: "MBP Process Quotes"
    type: left_outer
    relationship: one_to_many
    sql_on: ${processes.process_id} = ${process_quotes.process_id};;
  }

  join: process_quote_items {
    from: deel_mobility_process_quote_items
    view_label: "MBP Process Quotes Items"
    type: left_outer
    relationship: one_to_many
    sql_on: ${process_quotes.quote_id} = ${process_quote_items.quote_id};;
  }

  join: process_invoices {
    from: fact_invoices
    view_label: "MBP Process Invoices"
    type: left_outer
    relationship: one_to_one
    sql_on: ${process_quotes.invoice_id} = ${process_invoices.invoice_id} ;;
    fields: [process_invoices.amount_usd, process_invoices.sum_amount_usd, process_invoices.description, process_invoices.actual_amount_paid, process_invoices.admin_dash_link, process_invoices.receivable_status]
  }

  join: process_document_submissions {
    from: deel_mobility_process_document_submissions
    view_label: "MBP Process Document Submissions"
    type: left_outer
    relationship: one_to_many
    sql_on: ${processes.process_id} = ${process_document_submissions.process_id};;
  }

  join: file_exports {
    from: deel_mobility_file_exports
    view_label: "MBP File Exports"
    type: left_outer
    relationship: one_to_many
    sql_on: ${processes.process_id} = ${file_exports.process_id};;
  }

  join: ai_document_reviews {
    from: deel_mobility_ai_document_reviews
    view_label: "MBP AI Document Reviews"
    type: full_outer
    relationship: one_to_many
    sql_on: ${ai_document_reviews.document_id} = ${process_document_submissions.document_id};;
  }

  join: immigration_wallets {
    from: deel_mobility_immigration_wallets
    view_label: "MBP Immigration Wallets"
    type: full_outer
    relationship: one_to_many
    sql_on: ${cases.case_id} = ${immigration_wallets.case_id};;
  }

  join: document_types {
    from: deel_mobility_document_types
    view_label: "MBP Document Types"
    type: left_outer
    relationship: many_to_one
    sql_on: ${immigration_wallets.document_type_id} = ${document_types.document_type_id};;
  }

  join: visas {
    from: deel_mobility_visas
    view_label: "MBP Visas"
    type: full_outer
    relationship: one_to_one
    sql_on: ${deel_mobility_visa_applicants.contract_id} = ${visas.contract_id};;
  }

  join: visa_types {
    from: deel_mobility_visa_types
    view_label: "MBP Visa Types"
    type: full_outer
    relationship: many_to_one
    sql_on: ${visas.type_id} = ${visa_types.id};;
  }

  join: visa_applications {
    from: deel_mobility_visa_applications
    view_label: "MBP Visa Applications"
    type: left_outer
    relationship: one_to_many
    sql_on: ${visa_applications.contract_id} = ${deel_mobility_visa_applicants.contract_id} ;;
  }

  join: application_stage_duration {
    from: deel_mobility_application_stage_duration
    view_label: "MBP Visa Application Time in Status"
    type: left_outer
    relationship: one_to_many
    sql_on: ${visa_applications.visa_application_id} = ${application_stage_duration.id} ;;
  }

  join: visa_quotes {
    from: deel_mobility_visa_quotes
    view_label: "MBP Visa Quotes (Old)"
    type: left_outer
    relationship: one_to_many
    sql_on: ${visa_quotes.applicant_profile_id} = ${applicant_profile.profile_id} ;;
  }

  join: quotes_invoices {
    from: fact_invoices
    view_label: "MBP Visa Quotes Invoices (Old)"
    type: left_outer
    relationship: one_to_one
    sql_on: ${visa_quotes.invoice_id} = ${quotes_invoices.invoice_id} ;;
    fields: [quotes_invoices.amount_usd, quotes_invoices.sum_amount_usd]
  }

  join: mobility_quotes {
    from: deel_mobility_quotes
    view_label: "MBP Quotes (Previous)"
    type: full_outer
    relationship: one_to_many
    sql_on: ${deel_mobility_visa_applicants.contract_id} = ${mobility_quotes.contract_id};;
  }

  join: mobility_quote_line_items {
    from: deel_mobility_quote_line_items
    view_label: "MBP Quote Line Items (Previous)"
    type: left_outer
    relationship: one_to_many
    sql_on: ${mobility_quotes.quote_id} = ${mobility_quote_line_items.quote_id} ;;
  }

  join: mobility_invoices {
    from: fact_invoices
    view_label: "MBP Invoices (Previous)"
    type: left_outer
    relationship: one_to_one
    sql_on: ${mobility_quotes.invoice_id} = ${mobility_invoices.invoice_id} ;;
    fields: [mobility_invoices.amount_usd, mobility_invoices.sum_amount_usd, mobility_invoices.description]
  }

  join: mobility_invoicing_by_type {
    from: rpt_mobility_invoicing_by_type
    view_label: "MBP Invoicing by Type"
    type: full_outer
    relationship: one_to_one
    sql_on: ${mobility_quotes.invoice_id} = ${mobility_invoicing_by_type.invoice_id} ;;
  }

  join: visa_immigration_assessments {
    from: deel_mobility_visa_immigration_assessments
    view_label: "MBP VIA (Visa Immigration Assessments)"
    type: full_outer
    relationship: one_to_one
    sql_on: ${deel_mobility_visa_applicants.contract_oid} = ${visa_immigration_assessments.contract_oid};;
  }

  join: via_agent_profile {
    from: dim_profile
    view_label: "MBP VIA Agent Profile"
    type: left_outer
    relationship: many_to_one
    sql_on: ${via_agent_profile.profile_id} = ${visa_immigration_assessments.agent_profile_id} ;;
  }

  join: via_additional_questions {
    from: deel_mobility_via_additional_questions
    view_label: "MBP VIA Additional Questions"
    type:  left_outer
    relationship: one_to_many
    sql_on: ${via_additional_questions.assessment_id} = ${visa_immigration_assessments.id};;
  }

  join: via_stage_duration {
    from: deel_mobility_via_stage_duration
    view_label: "MBP VIA Time in Status"
    type: left_outer
    relationship: one_to_many
    sql_on: ${visa_immigration_assessments.id} = ${via_stage_duration.id} ;;
  }

  join: via_support_requests {
    from: deel_mobility_support_requests
    view_label: "MBP VIA Support Requests"
    type: left_outer
    relationship: one_to_many
    sql_on: ${visa_immigration_assessments.id} = ${via_support_requests.assessment_id} ;;
  }

  join: via_quotes {
    from: deel_mobility_quotes
    view_label: "MBP VIA Quotes"
    type: left_outer
    relationship: one_to_one
    sql_on: ${visa_immigration_assessments.id} = ${via_quotes.related_ticket_id} and ${via_quotes.related_ticket_type} = 'VISA_IMMIGRATION_ASSESSMENT';;
  }

  join: via_quote_line_items {
    from: deel_mobility_quote_line_items
    view_label: "MBP VIA Quote Line Items"
    type: left_outer
    relationship: one_to_many
    sql_on: ${via_quotes.quote_id} = ${via_quote_line_items.quote_id} ;;
  }

  join: via_invoices {
    from: fact_invoices
    view_label: "MBP VIA Invoices"
    type: left_outer
    relationship: one_to_one
    sql_on: ${via_quotes.invoice_id} = ${via_invoices.invoice_id} ;;
    fields: [via_invoices.amount_usd, via_invoices.sum_amount_usd]
  }

  join: work_authorization_verifications {
    from: deel_mobility_work_authorization_verifications
    view_label: "MBP WAV (Work Authorization Verifications)"
    type: full_outer
    relationship: one_to_many
    sql_on: ${deel_mobility_visa_applicants.contract_oid} = ${work_authorization_verifications.contract_oid};;
  }

  join: wav_agent_profile {
    from: dim_profile
    view_label: "MBP WAV Agent Profile"
    type: left_outer
    relationship: many_to_one
    sql_on: ${wav_agent_profile.profile_id} = ${work_authorization_verifications.agent_profile_id} ;;
  }

  join: wav_csm_profile {
    from: dim_profile
    view_label: "MBP WAV CSM Profile"
    type: left_outer
    relationship: many_to_one
    sql_on: ${wav_csm_profile.profile_id} = ${work_authorization_verifications.customer_success_profile_id} ;;
  }

  join: wav_ee_profile {
    from: dim_profile
    view_label: "MBP WAV Employee Experience Profile"
    type: left_outer
    relationship: many_to_one
    sql_on: ${wav_ee_profile.profile_id} = ${work_authorization_verifications.employee_experience_profile_id} ;;
  }

  join: wav_stage_duration {
    from: deel_mobility_wav_stage_duration
    view_label: "MBP WAV Time in Status"
    type: left_outer
    relationship: one_to_many
    sql_on: ${work_authorization_verifications.id} = ${wav_stage_duration.id} ;;
  }

  join: wav_support_requests {
    from: deel_mobility_support_requests
    view_label: "MBP WAV Support Requests"
    type: left_outer
    relationship: one_to_many
    sql_on: ${work_authorization_verifications.id} = ${via_support_requests.authorization_id} ;;
  }

  join: wav_quotes {
    from: deel_mobility_quotes
    view_label: "MBP WAV Quotes"
    type: left_outer
    relationship: one_to_one
    sql_on: ${work_authorization_verifications.id} = ${wav_quotes.related_ticket_id} and ${wav_quotes.related_ticket_type} = 'WORK_AUTHORIZATION_VERIFICATION';;
  }

  join: wav_quote_line_items {
    from: deel_mobility_quote_line_items
    view_label: "MBP WAV Quote Line Items"
    type: left_outer
    relationship: one_to_many
    sql_on: ${wav_quotes.quote_id} = ${wav_quote_line_items.quote_id} ;;
  }

  join: wav_invoices {
    from: fact_invoices
    view_label: "MBP WAV Invoices"
    type: left_outer
    relationship: one_to_one
    sql_on: ${wav_quotes.invoice_id} = ${wav_invoices.invoice_id} ;;
    fields: [wav_invoices.amount_usd, wav_invoices.sum_amount_usd]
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
}

explore: fact_eor_revenues {
  label: "Mobility Revenues"

  join: revenue_contracts {
    from: dim_contracts
    fields: [revenue_contracts.status, revenue_contracts.count, revenue_contracts.contract_type_group]
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_eor_revenues.contract_id} = ${revenue_contracts.contract_id} ;;
  }

  join: revenue_eor_contracts {
    from: dim_eor_contracts
    fields: []
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenue_contracts.contract_id} = ${revenue_eor_contracts.contract_id} ;;
  }

  join: employment_country {
    from:  dim_country
    type: full_outer
    relationship: many_to_one
    sql_on: ${revenue_eor_contracts.employment_country} = ${employment_country.alpha_2} ;;
  }

  join: contracts {
    from: dim_contracts
    fields: [contracts.status, contracts.contract_type, contracts.admin_dash_link]
    type: left_outer
    relationship: many_to_one
    sql_on: ${revenue_contracts.contract_id} = ${contracts.contract_id} ;;
  }

}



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
