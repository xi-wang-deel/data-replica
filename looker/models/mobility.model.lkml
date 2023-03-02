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
