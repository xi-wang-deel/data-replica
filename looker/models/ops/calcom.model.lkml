connection: "snowflake_analytics"
label: "Cal.com"

# Source schema includes
include: "@{calcom_PATH}/*/*.view.lkml"

# Specific other schemas includes, order alphabetically
include: "/looker/views/deel_growth/salesforce/*/*salesforce_prospects.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*salesforce_opportunities.view.lkml"
include: "/looker/views/deel_growth/salesforce/*/*salesforce_users.view.lkml"





################
#---EXPLORES---#
################

#{

explore: fact_calcom_routing_form_submissions {
  label: "Form Submissions"
  description: "This explore contains form submissions data from cal.com"


  from: fact_calcom_routing_form_submissions
  view_label: "1. Form Submissions"

  join: fact_calcom_bookings {
    view_label: "2. Bookings"
    relationship: one_to_one
    sql_on: ${fact_calcom_routing_form_submissions.routed_to_booking_uid} = ${fact_calcom_bookings.booking_uid} ;;
  }

  join: salesforce_prospects {
    view_label: "3. Salesforce Prospects"
    fields: [salesforce_prospects.prospect_dims*]
    relationship: many_to_one
    sql_on: ${fact_calcom_routing_form_submissions.email_id} = ${salesforce_prospects.prospect_email_id} ;;
  }
}


explore: fact_calcom_bookings {
  label: "Bookings"
  description: "This Explore measures the bookings by users"

  from: fact_calcom_bookings
  view_label: "1. Bookings"

  join: salesforce_prospects {
    view_label: "2. Salesforce Prospects"
    fields: [salesforce_prospects.prospect_dims*]
    relationship: many_to_one
    sql_on: lower(${fact_calcom_bookings.requestor_email_id}) = lower(${salesforce_prospects.prospect_email_id}) ;;
  }

  join: salesforce_opportunities {
    view_label: "3. Salesforce Opportunities"
    fields: [salesforce_opportunities.opportunity_owner_id, salesforce_opportunities.opportunity_type, salesforce_opportunities.lifecycle_opportunity_type,
      salesforce_opportunities.product_code_list]
    relationship: many_to_one
    sql_on: ${fact_calcom_bookings.salesforce_opportunity_id} = ${salesforce_opportunities.opportunity_id} ;;
  }

  join: opportunity_owner {
    view_label: "Salesforce Users"
    from: salesforce_users
    fields: [opportunity_owner.email, opportunity_owner.manager, opportunity_owner.manager_name, opportunity_owner.name, opportunity_owner.region, opportunity_owner.role, opportunity_owner.segment, opportunity_owner.sub_region, opportunity_owner.team, opportunity_owner.title]
    relationship: many_to_one
    sql_on: ${salesforce_opportunities.opportunity_owner_id} = ${opportunity_owner.user_id} ;;
  }

  join: booking_host {
    view_label: "Salesforce Users"
    from: salesforce_users
    fields: [booking_host.email, booking_host.manager, booking_host.manager_name, booking_host.name, booking_host.region, booking_host.role, booking_host.segment, booking_host.sub_region, booking_host.team, booking_host.title]
    relationship: many_to_one
    sql_on: lower(${fact_calcom_bookings.booking_host_email}) = lower(${booking_host.email}) ;;
  }

}

explore: fact_calcom_user_event_slots {
  label: "Event Slots"
  description: "This Explore provides detailed insights into user event slots, including bookings, availability, and user details."

  from: fact_calcom_user_event_slots
  view_label: "1. Event Slots"

  join: dim_calcom_users {
    view_label: "2. User Information"
    relationship: many_to_one
    sql_on: ${fact_calcom_user_event_slots.calcom_user_id} = ${dim_calcom_users.calcom_user_id} ;;
  }

  join: salesforce_users {
    view_label: "Salesforce Users"
    from: salesforce_users
    fields: [salesforce_users.email, salesforce_users.manager, salesforce_users.manager_name, salesforce_users.name, salesforce_users.region, salesforce_users.role, salesforce_users.segment, salesforce_users.sub_region, salesforce_users.team, salesforce_users.title]
    relationship: many_to_one
    sql_on: lower(${dim_calcom_users.email}) = lower(${salesforce_users.email}) ;;
  }
}

#}
