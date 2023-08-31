connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_admin/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_mobility/*.view.lkml"
#include: "../views/dbt_product_legalpad/*.view.lkml"
include: "../views/dbt_sales_legalpad/*.view.lkml"
include: "../views/dbt_emails/*.view.lkml"
include: "../views/dbt_eor/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"
include: "../views/dbt_jira/*/*.view.lkml"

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

}

explore: deel_customer_h1_b_activity {
  label: "Deel Customer H1B Activity"
  view_label: "Deel Customer H1B Activity"
  join: dim_organization {
    from: dim_organization
    type: left_outer
    relationship: one_to_one
    sql_on: ${deel_customer_h1_b_activity.organization_id} = ${dim_organization.organization_id} ;;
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

explore:  deel_mobility_work_authorization_verifications {
  label: "Mobility Work Authorization Verifications"
  view_label: "Mobility Work Authorization Verifications"

  join: dim_organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_organization.id} = ${deel_mobility_work_authorization_verifications.organization_id} ;;
  }

  join: agent_profile {
    from: dim_profile
    view_label: "Agent Profile"
    type: left_outer
    relationship: many_to_one
    sql_on: ${agent_profile.profile_id} = ${deel_mobility_work_authorization_verifications.agent_profile_id} ;;
  }

  join: dim_profile {
    from: dim_profile
    view_label: "Applicant Profile"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_profile.profile_id} = ${deel_mobility_work_authorization_verifications.applicant_profile_id} ;;
  }

  join: csm_profile {
    from: dim_profile
    view_label: "CSM Profile"
    type: left_outer
    relationship: many_to_one
    sql_on: ${csm_profile.profile_id} = ${deel_mobility_work_authorization_verifications.customer_success_profile_id} ;;
  }

  join: ee_profile {
    from: dim_profile
    view_label: "Employee Experience Profile"
    type: left_outer
    relationship: many_to_one
    sql_on: ${ee_profile.profile_id} = ${deel_mobility_work_authorization_verifications.employee_experience_profile_id} ;;
  }

  join: deel_mobility_wav_stage_duration {
    from: deel_mobility_wav_stage_duration
    view_label: "WAV Time in Status"
    type: left_outer
    relationship: one_to_many
    sql_on: ${deel_mobility_work_authorization_verifications.id} = ${deel_mobility_wav_stage_duration.id} ;;
  }

  join: master_country_teams {
    from: master_country_teams
    view_label: "Mobility Country Owner"
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_mobility_work_authorization_verifications.applicant_residence_country} = ${master_country_teams.country_code} ;;
  }

  join: salesforce_model {
    type:  left_outer
    relationship: one_to_many
    sql_on:  ${dim_organization.account_id} = ${salesforce_model.account_id};;
  }

  join: deel_mobility_quotes {
    from: deel_mobility_quotes
    view_label: "Quotes"
    type: left_outer
    relationship: one_to_one
    sql_on: ${deel_mobility_work_authorization_verifications.id} = ${deel_mobility_quotes.related_ticket_id} ;;
  }

  join: deel_mobility_quote_line_items {
    from: deel_mobility_quote_line_items
    view_label: "Quote Line Items"
    type: left_outer
    relationship: one_to_many
    sql_on: ${deel_mobility_quotes.quote_id} = ${deel_mobility_quote_line_items.quote_id} ;;
  }

  join: fact_contracts {
    from: fact_contracts
    view_label: "Contracts"
    fields: [contract_id, contract_oid]
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_mobility_work_authorization_verifications.contract_oid} = ${fact_contracts.contract_oid} ;;
  }

  join: fact_eor_contracts {
    from: fact_eor_contracts
    view_label: "EOR Contracts"
    fields: [contract_id, employment_country]
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_contracts.contract_id} = ${fact_eor_contracts.contract_id} ;;
  }

  join: employment_country {
    from: dim_country
    view_label: "Employment Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_eor_contracts.employment_country} = ${employment_country.alpha_2} ;;
  }
}

explore:  deel_mobility_visas {
  label: "Mobility Visas"
  view_label: "Mobility Visas"

  join: deel_mobility_visa_applicants {
    from: deel_mobility_visa_applicants
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_mobility_visas.applicant_id} = ${deel_mobility_visa_applicants.id} ;;
  }

  join: dim_profile {
    from: dim_profile
    view_label: "Applicant Profile"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_profile.profile_id} = ${deel_mobility_visa_applicants.profile_id} ;;
  }

  join: dim_organization {
    from: dim_organization
    view_label: "Applicant Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_profile.last_organization_id} = ${dim_organization.id} ;;
  }
}

explore:  deel_mobility_visa_immigration_assessments {
  label: "Mobility Visa Immigration Assessments"
  view_label: "Mobility Visa Immigration Assessments"

  join: dim_profile {
    from: dim_profile
    view_label: "Applicant Profile"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_profile.profile_id} =${deel_mobility_visa_immigration_assessments.applicant_profile_id} ;;
  }

  join: agent_profile {
    from: dim_profile
    view_label: "Agent Profile"
    type: left_outer
    relationship: many_to_one
    sql_on: ${agent_profile.profile_id} = ${deel_mobility_visa_immigration_assessments.agent_profile_id} ;;
  }

  join: dim_organization {
    from: dim_organization
    view_label: "Applicant Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_mobility_visa_immigration_assessments.organization_id} = ${dim_organization.id} ;;
  }

  join: deel_mobility_via_additional_questions {
    from: deel_mobility_via_additional_questions
    view_label: "VIA Additional Questions"
    type:  left_outer
    relationship: one_to_many
    sql_on: ${deel_mobility_via_additional_questions.assessment_id} = ${deel_mobility_visa_immigration_assessments.id};;
  }

  join: deel_mobility_via_stage_duration {
    from: deel_mobility_via_stage_duration
    view_label: "VIA Time in Status"
    type: left_outer
    relationship: one_to_many
    sql_on: ${deel_mobility_visa_immigration_assessments.id} = ${deel_mobility_via_stage_duration.id} ;;
  }

  join: master_country_teams {
    from: master_country_teams
    view_label: "Mobility Country Owner"
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_mobility_visa_immigration_assessments.applicant_residence_country} = ${master_country_teams.country_code} ;;
  }

  join: salesforce_model {
    type:  left_outer
    relationship: one_to_many
    sql_on:  ${dim_organization.account_id} = ${salesforce_model.account_id};;
  }

  join: deel_mobility_quotes {
    from: deel_mobility_quotes
    view_label: "Quotes"
    type: left_outer
    relationship: one_to_one
    sql_on: ${deel_mobility_visa_immigration_assessments.id} = ${deel_mobility_quotes.related_ticket_id} ;;
  }

  join: deel_mobility_quote_line_items {
    from: deel_mobility_quote_line_items
    view_label: "Quote Line Items"
    type: left_outer
    relationship: one_to_many
    sql_on: ${deel_mobility_quotes.quote_id} = ${deel_mobility_quote_line_items.quote_id} ;;
  }

  join: fact_invoices {
    from: fact_invoices
    view_label: "Invoices"
    type: left_outer
    relationship: one_to_one
    sql_on: ${deel_mobility_quotes.invoice_id} = ${fact_invoices.invoice_id} ;;
    fields: [fact_invoices.amount_usd, fact_invoices.sum_amount_usd]
  }

  join: dim_country {
    from: dim_country
    view_label: "Applicant Work Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_mobility_visa_immigration_assessments.applicant_residence_country} = ${dim_country.alpha_2} ;;
  }

  join: fact_contracts {
    from: fact_contracts
    view_label: "Contracts"
    fields: [contract_id, contract_oid]
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_mobility_visa_immigration_assessments.contract_oid} = ${fact_contracts.contract_oid} ;;
  }

  join: fact_eor_contracts {
    from: fact_eor_contracts
    view_label: "EOR Contracts"
    fields: [contract_id, employment_country]
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_contracts.contract_id} = ${fact_eor_contracts.contract_id} ;;
  }

  join: employment_country {
    from: dim_country
    view_label: "Employment Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_eor_contracts.employment_country} = ${employment_country.alpha_2} ;;
  }
}

explore: deel_mobility_support_requests {
  label: "Mobility Visa Support Requests"
  view_label: "Mobility Visa Support Requests"

  join: deel_mobility_visa_immigration_assessments {
    from: deel_mobility_visa_immigration_assessments
    view_label: "Visa Immigration Assessment"
    type: left_outer
    relationship: many_to_many
    sql_on: ${deel_mobility_visa_immigration_assessments.id} = ${deel_mobility_support_requests.assessment_id} ;;
  }

}

explore:  deel_mobility_visa_applications {
  label: "Mobility Visa Applications"
  view_label: "Mobility Visa Applications"

  join: deel_mobility_visa_applicants {
    from: deel_mobility_visa_applicants
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_mobility_visa_applications.applicant_id} = ${deel_mobility_visa_applicants.id} ;;
  }

  join: dim_profile {
    from: dim_profile
    view_label: "Applicant Profile"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_profile.profile_id} = ${deel_mobility_visa_applicants.profile_id} ;;
  }

}

explore: deel_mobility_visa_quotes {
  label: "Mobility Visa Quotes"
  view_label: "Mobility Visa Quotes"

  join: deel_mobility_visa_applicants {
    from: deel_mobility_visa_applicants
    view_label: "Applicant Mobility Information"
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_mobility_visa_quotes.applicant_profile_id} = ${deel_mobility_visa_applicants.profile_id} ;;
  }

  join: dim_profile {
    from: dim_profile
    view_label: "Applicant Profile"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_profile.profile_id} = ${deel_mobility_visa_quotes.applicant_profile_id} ;;
  }

  join: dim_organization {
    from: dim_organization
    view_label: "Applicant Organization"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_profile.last_organization_id} = ${dim_organization.id} ;;
  }

  join: fact_invoices {
    from: fact_invoices
    type: left_outer
    relationship: one_to_one
    sql_on: ${deel_mobility_visa_quotes.invoice_id} = ${fact_invoices.invoice_id} ;;
  }

  join: team {
    from: dim_team
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_invoices.team_id} = ${team.team_id} ;;
  }

}

explore: deel_mobility_wait_list_requests {
  label: "Mobility Wait List Requests"
  view_label: "Mobility Wait List Requests"

  join: dim_profile {
    from: dim_profile
    view_label: "Requestor Profile"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_profile.profile_id} = ${deel_mobility_wait_list_requests.requestor_profile_id} ;;
  }

  join: dim_country {
    from: dim_country
    view_label: "Work Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_country.alpha_2} = ${deel_mobility_wait_list_requests.recipient_work_country}::text ;;
  }

  join: nationality_country {
    from: dim_country
    view_label: "Nationality Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${nationality_country.alpha_2} = ${deel_mobility_wait_list_requests.recipient_nationality}::text ;;
  }
}

explore: deel_mobility_additional_immigration_fees {
  from: deel_mobility_quotes
  label: "Mobility Additional Immigration Fees"
  view_label: "Mobility Additional Immigration Fees"

  join: deel_mobility_quote_line_items {
    from: deel_mobility_quote_line_items
    view_label: "Quote Line Items"
    type: left_outer
    relationship: one_to_many
    sql_on: ${deel_mobility_additional_immigration_fees.quote_id} = ${deel_mobility_quote_line_items.quote_id} ;;
  }

  join: deel_mobility_work_authorization_verifications {
    from: deel_mobility_work_authorization_verifications
    view_label: "Work Authorization Verifications"
    type: left_outer
    relationship: one_to_one
    sql_on: ${deel_mobility_additional_immigration_fees.related_ticket_id} = ${deel_mobility_work_authorization_verifications.id} and ${deel_mobility_additional_immigration_fees.related_ticket_type} = 'WORK_AUTHORIZATION_VERIFICATION' ;;
  }

  join: deel_mobility_visa_immigration_assessments {
    from: deel_mobility_visa_immigration_assessments
    view_label: "Visa Immigration Assessments"
    type: left_outer
    relationship: one_to_one
    sql_on: ${deel_mobility_additional_immigration_fees.related_ticket_id} = ${deel_mobility_visa_immigration_assessments.id} and ${deel_mobility_additional_immigration_fees.related_ticket_type} = 'VISA_IMMIGRATION_ASSESSMENT' ;;
  }

  join: dim_profile {
    from: dim_profile
    view_label: "WAV Agent Information"
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_mobility_work_authorization_verifications.agent_profile_id} = ${dim_profile.profile_id} ;;
  }

  join: dim_profile_via {
    from: dim_profile
    view_label: "VIA Agent Information"
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_mobility_visa_immigration_assessments.agent_profile_id} = ${dim_profile.profile_id} ;;
  }

  join: fact_contracts {
    view_label: "Fact Contracts"
    type: left_outer
    relationship: one_to_one
    sql_on: ${deel_mobility_additional_immigration_fees.contract_oid} = ${fact_contracts.contract_oid} ;;
  }
}

explore: mobility_tickets_over_time_by_type {
  view_label: "Mobility Jira vs. Platform Tickets"

  join: fact_jira_issues {
    view_label: "Jira Issues"
    type: left_outer
    relationship: one_to_one
    sql_on: ${mobility_tickets_over_time_by_type.id} = ${fact_jira_issues.id} ;;
    sql_where: ${mobility_tickets_over_time_by_type.type} = 'jira';;
    fields: [fact_jira_issues.id, fact_jira_issues.assignee, fact_jira_issues.issue_summary, fact_jira_issues.issue_type,
      fact_jira_issues.issue_description, fact_jira_issues.all_countries, fact_jira_issues.gm_country , fact_jira_issues.gm_contract_id ,
      fact_jira_issues.gm_request_type , fact_jira_issues.gm_request_subtype , fact_jira_issues.gm_visa_type_array , fact_jira_issues.created_day_date]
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
