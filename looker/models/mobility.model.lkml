connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_mobility/*.view.lkml"
#include: "../views/dbt_product_legalpad/*.view.lkml"
#include: "../views/dbt_sales_legalpad/*/*.view.lkml"

################
#---EXPLORES---#
################

explore: legalpad_visa_cases {
  label: "Legalpad Mobility Cases, Submissions, and Beneficiaries"
  view_label: "Legalpad Mobility Cases, Submissions, and Beneficiaries"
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
}
