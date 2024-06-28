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
include: "../views/dbt_deel_hr/time_off_requests.view.lkml"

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

  join: dim_eor_contracts {
    from: dim_eor_contracts
    view_label: "EOR Contracts Consolidated"
    fields: [contract_id, employment_country]
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_contracts.contract_id} = ${dim_eor_contracts.contract_id} ;;
  }

  join: employment_country {
    from: dim_country
    view_label: "Employment Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_eor_contracts.employment_country} = ${employment_country.alpha_2} ;;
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
    from: dim_eor_contracts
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
      fact_jira_issues.gm_request_type , fact_jira_issues.gm_request_subtype , fact_jira_issues.gm_visa_type_array , fact_jira_issues.created_at_date]
  }
}

explore:  deel_mobility_visa_applicants {
  label: "Mobility Teams Explore"
  view_label: "MBP Applicant"

  ######## Supporting Tables #########

  join: applicant_profile {
    from: dim_profile
    view_label: "SP Applicant Profile"
    type: left_outer
    relationship: one_to_one
    sql_on: ${deel_mobility_visa_applicants.profile_id} = ${applicant_profile.profile_id} ;;
  }

  join: contract {
    from: fact_contracts
    view_label: "SP Contracts"
    type: full_outer
    relationship: one_to_one
    sql_on: ${deel_mobility_visa_applicants.contract_id} = ${contract.contract_id} ;;
  }

    join: dim_organization {
      from: dim_organization
      view_label: "SP Organization"
      type: left_outer
      relationship: many_to_one
      sql_on: ${contract.organization_id} = ${dim_organization.id};;
    }

    join: organization {
      from: dim_organization
      view_label: "SP Organization"
      type: left_outer
      relationship: many_to_one
      sql_on: ${contract.organization_id} = ${organization.id};;
    }

      join: salesforce_model {
        view_label: "SP Salesforce Model"
        type:  left_outer
        relationship: one_to_many
        sql_on:  ${organization.account_id} = ${salesforce_model.account_id};;
      }

  ######## CHURN #########

    join: churn_and_retention{
      view_label: "CHURN Metrics Monthly"
      type: left_outer
      relationship: one_to_many
      sql_on: ${churn_and_retention.contract_id} = ${contract.contract_id} ;;
    }


  ######## REVENUE #########

    join: revenues {
      view_label: "REV Contract Revenues"
      type: left_outer
      relationship: one_to_many
      sql_on: ${revenues.contract_id} = ${contract.contract_id} ;;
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
        sql_on: ${fact_eor_revenues.contract_id} = ${contract.contract_id} ;;
      }

      join: deel_vs_legalpad_revenue {
        view_label: "REV Deel vs Legalpad Accounting"
        from: rpt_mobility_deel_vs_legalpad_revenue
        type: full_outer
        relationship: many_to_many
        sql_on: ${revenues.ref_id}::varchar = ${deel_vs_legalpad_revenue.transaction_id}::varchar ;;
      }


  ######## EOR #########
    join: dim_eor_contracts {
      from: dim_eor_contracts
      view_label: "EOR Contracts Consolidated"
      type: left_outer
      sql_on: ${contract.contract_id} = ${dim_eor_contracts.contract_id} ;;
      relationship: one_to_one
    }

      join: eor_sow {
        from: fact_eor_sow
        view_label: "EOR Sow"
        type: left_outer
        sql_on: ${dim_eor_contracts.eor_contract_id} = ${eor_sow.eor_contract_id} ;;
        relationship: one_to_many
      }

      join: employee_contract {
        from: fact_contracts
        view_label: "EOR Employee Contract"
        type: left_outer
        sql_on: ${dim_eor_contracts.employee_contract_id} = ${employee_contract.contract_id} ;;
        relationship: many_to_one
      }

      join: employment_country {
        from: dim_country
        view_label: "EOR Employment Country"
        type: left_outer
        relationship: many_to_one
        sql_on: ${dim_eor_contracts.employment_country} = ${employment_country.alpha_2} ;;
      }

      join: eor_country_data {
        from: dim_eor_country_data
        view_label: "EOR Country Data"
        type: left_outer
        sql_on: ${dim_eor_contracts.employment_country} = ${eor_country_data.country_code} and ${dim_eor_contracts.country_data_version_id} = ${eor_country_data.country_data_id};;
        relationship: many_to_one
      }

      join: time_off_requests {
        from: time_off_requests
        view_label: "EOR SP Time Offs"
        type: left_outer
        relationship: one_to_many
        sql_on: ${dim_eor_contracts.employee_profile_id} = ${time_off_requests.requestor_profile_id} ;;
        fields: [start_date_raw]
      }

      join: contract_hourly_report {
        from: fact_hourly_report
        view_label: "EOR SP Contract Hourly Report"
        type: left_outer
        sql_on: ${dim_eor_contracts.contract_id} = ${contract_hourly_report.contract_id} ;;
        relationship: one_to_many
        fields: [reviewed_raw, created_raw, hourly_report_id]
      }

      join: payrolls {
        from: fact_eor_payrolls
        view_label: "EOR SP Payrolls"
        type: left_outer
        sql_on: ${dim_eor_contracts.eor_contract_id} = ${payrolls.eor_contract_id} ;;
        relationship: one_to_many
        fields: [lock_time]
      }

        join: payroll_hourly_report  {
          from: fact_eor_payroll_hourly_report
          view_label: "EOR SP Payroll Hourly Report"
          type: left_outer
          relationship: many_to_one
          sql_on: ${payroll_hourly_report.payroll_id} = ${payrolls.payroll_id}
            and ${payroll_hourly_report.hourly_report_id} = ${contract_hourly_report.hourly_report_id} ;;
          fields: [payroll_id]
        }

      join: eor_contract_benefits {
        from: fact_eor_contract_benefits
        view_label: "EOR SP Contract Benefits"
        type: left_outer
        sql_on: ${dim_eor_contracts.eor_contract_id} = ${eor_contract_benefits.eor_contract_id} ;;
        relationship: many_to_one
        fields: [ended_raw]
      }

      join: i9_sections_1 {
        from: i9_sections_1
        view_label: "EOR SP I9 section 1"
        type: left_outer
        sql_on: ${dim_eor_contracts.employee_contract_id} = ${i9_sections_1.contract_id} ;;
        relationship: one_to_many
        fields: [status]
      }

      join: i9_sections_2 {
        from: i9_sections_2
        view_label: "EOR SP I9 section 2"
        type: left_outer
        sql_on: ${dim_eor_contracts.employee_contract_id} = ${i9_sections_2.contract_id} ;;
        relationship: one_to_many
        fields: [status]
      }

  join: fact_ba_benefits {
    view_label: "Benefits Admin Contracts"
    type: left_outer
    sql_on: ${fact_ba_benefits.contract_id} = ${dim_eor_contracts.contract_id} ;;
    relationship: one_to_many
  }

  ######## Mobility #########

    join: subscriptions {
      from: deel_mobility_subscriptions
      view_label: "MBP Subscriptions"
      type: left_outer
      relationship: one_to_one
      sql_on: ${contract.contract_oid} = ${subscriptions.contract_oid};;
    }

  join: cases {
    from: deel_mobility_cases
    view_label: "MBP Cases"
    type: full_outer
    relationship: one_to_many
    sql_on: ${contract.contract_oid} = ${cases.contract_oid};;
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

        join: file_exports {
          from: deel_mobility_file_exports
          view_label: "MBP File Exports"
          type: left_outer
          relationship: one_to_many
          sql_on: ${processes.process_id} = ${file_exports.process_id};;
        }

      join: process_document_submissions {
        from: deel_mobility_process_document_submissions
        view_label: "MBP Process Document Submissions"
        type: left_outer
        relationship: one_to_many
        sql_on: ${processes.process_id} = ${process_document_submissions.process_id};;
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
    sql_on: ${contract.contract_id} = ${visas.contract_id};;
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
    sql_on: ${visa_applications.contract_id} = ${contract.contract_id} ;;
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
    sql_on: ${visa_quotes.applicant_profile_id} = ${deel_mobility_visa_applicants.profile_id} ;;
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
    sql_on: ${contract.contract_id} = ${mobility_quotes.contract_id};;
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
    sql_on: ${contract.contract_oid} = ${visa_immigration_assessments.contract_oid};;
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
    sql_on: ${contract.contract_oid} = ${work_authorization_verifications.contract_oid};;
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
    sql_on: ${contract.contract_id} = ${all_mobility_tickets.contract_id};;
  }

    join: fact_jira_issues {
      view_label: "SP Jira Issues"
      type: left_outer
      relationship: one_to_one
      sql_on: ${all_mobility_tickets.id}::varchar = ${fact_jira_issues.id}::varchar ;;
      sql_where: ${all_mobility_tickets.type} = 'jira';;
      fields: [fact_jira_issues.id, fact_jira_issues.assignee, fact_jira_issues.issue_summary, fact_jira_issues.issue_type,
        fact_jira_issues.issue_description, fact_jira_issues.all_countries, fact_jira_issues.gm_country , fact_jira_issues.gm_contract_id ,
        fact_jira_issues.gm_request_type , fact_jira_issues.gm_request_subtype , fact_jira_issues.gm_visa_type_array , fact_jira_issues.created_at_date,
        fact_jira_issues.global_mobility_ticket_category, fact_jira_issues.issue_project_key]
    }
}

explore: deel_mobility_retention {
}

explore: fact_eor_revenues {
  label: "Mobility Revenues"

  join: revenue_contracts {
    from: fact_contracts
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
    from: fact_contracts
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
