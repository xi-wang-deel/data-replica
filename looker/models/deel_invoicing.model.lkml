connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/_deprecated_views/salesforce/*/*salesforce_model.view.lkml"

include: "/looker/views/fintech/payments/invoices/*/*.view.lkml"

# Specific other schemas includes, order alphabetically


include: "/looker/views/contracts/sorted/*/*sorted_auth_user.view.lkml"
include: "/looker/views/contracts/sorted/*/*sorted_business.view.lkml"

include: "/looker/views/core/*/*dim_organization.view.lkml"

include: "/looker/views/deel_growth/salesforce/*/*salesforce_prospects.view.lkml"



#case sensistivity
case_sensitive: no

################
#---EXPLORES---#
################


explore: deel_invoicing_line_item {
  label: "External Invoicing"
  view_label: "Invoice Line Item"
  join:  deel_invoicing_invoice{
    view_label: "Invoice"
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_invoicing_invoice.invoice_id} = ${deel_invoicing_line_item.invoice_id} ;;
  }

  join: sorted_business {
    view_label: "Business"
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_invoicing_invoice.issuer_id} = ${sorted_business.business_id} ;;
  }

  join: sorted_auth_user {
    view_label: "Auth User"
    type: left_outer
    relationship: many_to_one
    sql_on: ${sorted_business.owning_user_id} = ${sorted_auth_user.auth_user_id} ;;
  }

  join: dim_organization {
  # view_label: "External Client Becomes Deel Client"
  # hiding to keep the explore clean
  view_label: ""
  type: left_outer
  relationship: many_to_one
  sql_on: lower(${deel_invoicing_invoice.recipient_name}) = lower(${dim_organization.company_name})
          AND ${deel_invoicing_invoice.created_raw} < ${dim_organization.created_at_raw};;
  }

  join: salesforce_prospects {
    # view_label: "External Client Becomes SF Lead"
    # hiding to keep the explore clean
    view_label: ""
    fields: [salesforce_prospects.prospect_dims*]
    type: left_outer
    relationship: many_to_many
    sql_on: lower(${deel_invoicing_invoice.recipient_name}) = lower(${salesforce_prospects.prospect_company})
      AND ${deel_invoicing_invoice.created_raw} < ${salesforce_prospects.prospect_created_raw};;
  }

  join: salesforce_model {
    # view_label: "External Client Is Non-Closed SF Qualified Lead"
    # hiding to keep the explore clean
    view_label: ""
    type: left_outer
    relationship: many_to_many
    sql_on: lower(${deel_invoicing_invoice.recipient_name}) = lower(${salesforce_model.account_name})
      AND ${deel_invoicing_invoice.created_raw} > ${salesforce_model.account_created_date_date}
      AND ${salesforce_model.stage_name} not in ('Closed Won');;
  }

  join: marketing_interaction {
    from: salesforce_prospects
    # view_label: "External Client Interacted With Deel Marketing Tools After Receiving The Invoice (But Not a Deel Client yet)"
    # hiding to keep the explore clean
    view_label: ""
    fields: [marketing_interaction.prospect_dims*]
    type: left_outer
    relationship: many_to_many
    sql_on: lower(${deel_invoicing_invoice.recipient_name}) = lower(${salesforce_prospects.prospect_company})
      AND ${deel_invoicing_invoice.created_raw} < ${salesforce_prospects.prospect_created_raw}
      -- excluding prospects that might be clients
      AND ${salesforce_prospects.is_won} = false
      -- including any marketing contact
      AND ${salesforce_prospects.lead_source_category} = 'Inbound-Marketing'
      -- the falw is that it includes companies that might already qualify as accounts
      ;;
  }
}
