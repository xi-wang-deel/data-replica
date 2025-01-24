connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/_deprecated_views/mobility/legalpad/*/*.view.lkml"

include: "/looker/views/mobility/legalpad/*/*.view.lkml"


# Specific other schemas includes, order alphabetically



################
#---EXPLORES---#
################

explore: legalpad_salesforce_model {
  label: "Salesforce Model with Leads, Opportunities, and Accounts"
  view_label: "Salesforce Model with Leads, Opportunities, and Accounts"
  join: legalpad_opportunities_with_product_line_items {
    from: legalpad_opportunities_with_product_line_items
    type: left_outer
    relationship: one_to_many
    sql_on: ${legalpad_salesforce_model.opportunity_id} = ${legalpad_opportunities_with_product_line_items.opportunity_id} ;;
  }

  join: legalpad_sales_calls {
    from: legalpad_sales_calls
    type: left_outer
    relationship: many_to_many
    sql_on: ${legalpad_salesforce_model.lead_id} = ${legalpad_sales_calls.lead_id} ;;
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

explore: legalpad_salesforce_contacts {
  label: "Salesforce Contact Model"
  join: legalpad_salesforce_opportunity_contact_roles {
    from: legalpad_salesforce_opportunity_contact_roles
    type: left_outer
    relationship: many_to_many
    sql_on: ${legalpad_salesforce_opportunity_contact_roles.opportunity_id} = ${legalpad_salesforce_contacts.contact_id}  ;;
  }

  join: legalpad_salesforce_users {
    from: legalpad_salesforce_users
    type: left_outer
    relationship: many_to_many
    sql_on: ${legalpad_salesforce_contacts.owner_id} = ${legalpad_salesforce_users.user_id} ;;
  }

  join: legalpad_salesforce_model {
    from: legalpad_salesforce_model
    type: left_outer
    relationship: many_to_many
    sql_on: ${legalpad_salesforce_opportunity_contact_roles.opportunity_id} = ${legalpad_salesforce_model.opportunity_id} ;;
  }
}
