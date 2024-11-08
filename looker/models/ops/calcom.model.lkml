connection: "snowflake_analytics"
label: "Cal.com"

# Source schema includes
include: "@{calcom_PATH}/*/*.view.lkml"

# Specific other schemas includes, order alphabetically
include: "/looker/views/dbt_marketing/salesforce_opportunities.view.lkml"
include: "/looker/views/dbt_marketing/*/*salesforce_users.view.lkml"





################
#---EXPLORES---#
################

#{

explore: fact_calcom_bookings {
  label: "Bookings"
  description: "This Explore measures the bookings by users"

  from: fact_calcom_bookings
  view_label: "1. Bookings"

  join: salesforce_opportunities {
    view_label: "2. Salesforce Opportunities"
    fields: [salesforce_opportunities.opportunity_owner_id, salesforce_opportunities.opportunity_type, salesforce_opportunities.lifecycle_opportunity_type,
      salesforce_opportunities.product_code_list]
    relationship: many_to_one
    sql_on: ${fact_calcom_bookings.salesforce_opportunity_id} = ${salesforce_opportunities.opportunity_id} ;;
  }
  join: salesforce_users {
    view_label: "2.1 Opportunity Owner"
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_owner_id} = ${salesforce_users.user_id} ;;
  }

}

#}
