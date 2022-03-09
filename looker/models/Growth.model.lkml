connection: "snowflake_analytics"

include: "../views/dbt_partnerships/*.view.lkml"
include: "../views/dbt_marketing/*.view.lkml"                # include all views in the views/ folder in this project
include: "../views/DBT/*.view.lkml"                # include all views in the views/ folder in this project
include: "../views/dbt_sales/*.view.lkml"

# # Select the views that should be a part of this model,
# # and define the joins that connect them together.
#
explore: inbound_leads {
  join: lead_country {
    type: left_outer
    from:  dim_country
    relationship: many_to_one
    sql_on: ${inbound_leads.country} = ${lead_country.alpha_2} ;;
  }

  join: partner_pricebook {
    #from: partner_pricebook
    from: dim_partnerships_manager
    type: left_outer
    relationship: many_to_one
    sql_on: ${inbound_leads.partner_ref_code} = ${partner_pricebook.partner_ref_code} ;;
  }

  join: lead_owner {
    from: dim_salesforce_user
    type: left_outer
    relationship: many_to_one
    sql_on: ${inbound_leads.lead_owner} = ${lead_owner.user_id} ;;
  }

}

explore: gtm_funnel_action_date {
  join: dim_client_country {
    type: left_outer
    from:  dim_country
    relationship: many_to_one
    sql_on: ${gtm_funnel_action_date.country} = ${dim_client_country.alpha_2} ;;
  }
}

explore: multi_channel_ovierview_dashboard {}

explore: paid_performance {}

explore: paid_performance_with_countries {}

explore: inbound_leads_forecast_q421 {}

explore: mailing_list {}

explore: resource_downloads {}
#   join: orders {
#     relationship: many_to_one
#     sql_on: ${orders.id} = ${order_items.order_id} ;;
#   }
#
#   join: users {
#     relationship: many_to_one
#     sql_on: ${users.id} = ${orders.user_id} ;;
#   }
# }
