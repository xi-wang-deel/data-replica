connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_marketing/*.view.lkml"
include: "../views/dbt_partnerships/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"

################
#---EXPLORES---#
################

explore: salesforce_model {
  sql_always_where: ${partner_ref_code} is not null ;;
  label: "Leads and Opportunities"
  join: partner_pricebook {
    #from: partner_pricebook
    from: dim_partnerships_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model.partner_ref_code} = ${partner_pricebook.partner_ref_code} ;;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.account_id} = ${salesforce_model.account_id} ;;
  }

  join: fact_organization_activity {
    from: fact_organization_activity
    type: left_outer
    relationship: many_to_many
    sql_on: ${organization.id} = ${fact_organization_activity.organization_id} ;;
  }

}
