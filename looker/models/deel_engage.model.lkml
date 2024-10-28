connection: "snowflake_analytics"

# Source schema includes

include: "../views/dbt_deel_engage/*/*.view.lkml"

# Specific other schemas includes, order alphabetically

include: "../views/dbt_postgres_rds/dim_organization.view.lkml"



################
#---EXPLORES---#
################


explore: fact_deel_engage_assignments {
  view_label: "Assignments"
  label: "Deel Engage"

  join: company_users{
    view_label: "Workers (Company Users)"
    from: dim_deel_engage_company_users
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_deel_engage_assignments.company_user_id} =  ${company_users.company_user_id} ;;
  }

  join: companies {
    view_label: "Engage Organizations"
    from: dim_deel_engage_companies
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_deel_engage_assignments.company_id} = ${companies.company_id} ;;
  }
}

explore: dim_deel_engage_cs_onboarding_organizations {
  label: "Deel Engage Onboarding"
  view_label: "Deel Engage CS Onboarding"

  join: dim_organization {
    view_label: "Organzations"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_deel_engage_cs_onboarding_organizations.organization_id} = ${dim_organization.organization_id} ;;
  }
}
