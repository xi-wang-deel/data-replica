connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_marketing/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"

################
#---EXPLORES---#
################

explore: salesforce_model {
  sql_always_where: ${partner_ref_code} is not null ;;
  label: "Leads and Opportunities"
  join: partner_pricebook {
    from: dim_partnerships_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model.partner_ref_code} = ${partner_pricebook.partner_ref_code} and ${partner_pricebook.account_record_type} = 'Partner/Alliance';;
    fields: [
      partner_pricebook.account_id,
      partner_pricebook.account_name,
      partner_pricebook.account_type,
      partner_pricebook.partner_channel,
      partner_pricebook.partner_ref_code,
      partner_pricebook.partner_type,
      partner_pricebook.partnerships_manager,
      partner_pricebook.true_partner_manager
    ]
    sql_where: ${partner_pricebook.partner_ref_code} is not null
      ;;
  }

  join: customer_accounts_partner_pricebook {
    from: dim_partnerships_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${customer_accounts_partner_pricebook.partner_ref_code} = ${partner_pricebook.partner_ref_code} ;;
    fields: [
      customer_accounts_partner_pricebook.account_id,
      customer_accounts_partner_pricebook.account_name,
      customer_accounts_partner_pricebook.account_type,
      customer_accounts_partner_pricebook.partner_channel,
      customer_accounts_partner_pricebook.partner_ref_code,
      customer_accounts_partner_pricebook.partner_type,
      customer_accounts_partner_pricebook.partnerships_manager
    ]
    sql_where: ${customer_accounts_partner_pricebook.account_type} = 'Customer' and ${customer_accounts_partner_pricebook.partner_ref_code} is not null
      ;;
  }

  join: opportunity_team_partnership_manager {
    from: dim_partnerships_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model.account_id} = ${opportunity_team_partnership_manager.account_id} ;;
    fields: [
      opportunity_team_partnership_manager.account_id,
      opportunity_team_partnership_manager.account_name,
      opportunity_team_partnership_manager.account_type,
      opportunity_team_partnership_manager.partner_channel,
      opportunity_team_partnership_manager.partner_ref_code,
      opportunity_team_partnership_manager.partner_type,
      opportunity_team_partnership_manager.opportunity_team_partnership_manager,
      opportunity_team_partnership_manager.partnership_team_opportunity_id
    ]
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

  join: opportunity_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model.opportunity_owner_id} = ${opportunity_owner.user_id} ;;
  }

}
