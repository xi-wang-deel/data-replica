connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_revops/*.view.lkml"
include: "../views/dbt_sales/*.view.lkml"

##############
#---ACCESS---#
##############

access_grant: can_access_crediting_data {
  user_attribute: can_access_crediting_data
  allowed_values: ["yes"]
}

################
#---EXPLORES---#
################

explore: fact_organization_activity {
  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.id} = ${fact_organization_activity.organization_id} ;;
  }

  join: account_owner {
    from: dim_salesforce_user
    type: full_outer
    relationship: many_to_one
    sql_on: ${fact_organization_activity.account_owner_id} = ${account_owner.user_id} ;;
  }

  join: customer_success_manager {
    from: customer_success_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.csm_id} = ${customer_success_manager.user_id};;
  }

  join: organization_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${organization_country.alpha_2} ;;
  }
}

explore: salesforce_model {
  join: opportunity_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model.opportunity_owner_id} = ${opportunity_owner.user_id} ;;
  }

  join: shared_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model.shared_owner_id} = ${shared_owner.user_id} ;;
  }

  join: organization {
    from: dim_organization
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.account_id} = ${salesforce_model.account_id} ;;
  }

  join: organization_country {
    from:  dim_country
    type: left_outer
    relationship: many_to_one
    sql_on: ${organization.legal_entity_country_code} = ${organization_country.alpha_2} ;;
  }

  join: lead_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${salesforce_model.lead_owner_id} = ${lead_owner.user_id} ;;
  }

}

explore: base_sales_reporting {
  required_access_grants: [can_access_crediting_data]
  join: saas_fees_details {
    from: fact_saas_fees
    type: left_outer
    relationship: many_to_one
    sql_on: ${base_sales_reporting.team_id} = ${saas_fees_details.team_id} ;;
  }
}

explore: onboarding_report {}

explore: fact_quotas_attainment {
  required_access_grants: [can_access_crediting_data]
}

explore: dim_crediting_multipliers {
  required_access_grants: [can_access_crediting_data]
}

explore: dim_sales_quotas {
  required_access_grants: [can_access_crediting_data]
}
