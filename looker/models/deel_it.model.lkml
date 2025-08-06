connection: "snowflake_analytics"


# Specific other schemas includes, order alphabetically
include: "/looker/views/deel_it/*/*.view.lkml"
include: "/looker/views/core/*/*dim_organization.view.lkml"
include: "/looker/views/connectivity/integrations/base/fact_integrations.view.lkml"
include: "/looker/views/connectivity/integrations/refined/+fact_integrations.view.lkml"
include: "/looker/views/data/base/dim_deelers_categorization.view.lkml"

# restrict PII fields
access_grant: pii_field_access {
  user_attribute: can_access_pii_data
  allowed_values: ["yes"]
}

################
#---EXPLORES---#
################

explore: dim_deel_it_organizations_tiers {
  view_label: "» Deel IT Organization Tiers"
  description: "Explore organization tier changes over time using SCD2 methodology. Each record represents a period when an organization had a specific tier status (Free/Paid). Organizations start as Free tier and transition to Paid tier when they have active contracts."
}

explore: dim_deel_it_users {
  view_label: "» Deel IT Users"
}

explore: fact_deel_it_acquisition_monthly {
  view_label: "» Deel IT Monthly Acquisition Performance"
}

explore: fact_deel_it_assignments {
  view_label: "» Deel IT Assignments"
  description: "Explore for all Deel IT equipment assignments. We assign equipment etc to users as a core business of Deel IT "

  join: dim_deel_it_users {
    view_label: "Deel IT Users"

    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_deel_it_assignments.user_id} = ${dim_deel_it_users.user_id} ;;
    fields: [
      dim_deel_it_users.user_name,
      dim_deel_it_users.work_email_address,
      dim_deel_it_users.personal_email_address,
      dim_deel_it_users.hardware_policy_name,
      dim_deel_it_users.deel_hris_profile_uuid
    ]
  }

  join: dim_deelers_categorization {
    view_label: "Deelers"

    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_deelers_categorization.work_email} = ${dim_deel_it_users.work_email_address} ;;
    fields: [
      dim_deelers_categorization.manager_work_email,
      dim_deelers_categorization.department
    ]
  }
}

explore: dim_deelers_categorization {
  view_label: "» Deelers & Equipment"
  description: "Explore to check which items were assigned and delivered to Deelers"

  join: dim_deel_it_users {
    view_label: "Deel IT Users"
    type: left_outer
    relationship: one_to_one
    sql_on: ${dim_deelers_categorization.work_email} = ${dim_deel_it_users.work_email_address} ;;
    fields: [
      dim_deel_it_users.user_name,
      dim_deel_it_users.work_email_address,
      dim_deel_it_users.personal_email_address,
      dim_deel_it_users.hardware_policy_name,
      dim_deel_it_users.deel_hris_profile_uuid
    ]
  }

  join: fact_deel_it_assignments {
    view_label: "Deel IT Assignments and Deliveries"
    type: left_outer
    relationship: one_to_many
    sql_on:  ${dim_deel_it_users.user_id} = ${fact_deel_it_assignments.user_id};;
  }
}

explore: fact_deel_it_bookings {
  view_label: "» Deel IT Bookings"
}

explore: fact_deel_it_byod_order_items {
  view_label: "» Deel IT Byod Order Items"
}

explore: fact_deel_it_catalogue_daily {
  view_label: "» Deel IT Catalogue Daily"
}

explore: fact_deel_it_collection_requests {
  view_label: "» Deel IT Collection Requests"
  description: "Collection requests and their statuses"

  join: fact_deel_it_collection_request_items {
    view_label: "Deel IT Collection Request Items"
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_deel_it_collection_requests.id} = ${fact_deel_it_collection_request_items.collection_request_id} ;;
  }

  join: fact_deel_it_assignments{
    view_label: "Deel IT Assignments"
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_deel_it_collection_requests.collection_shipment_public_id} = ${fact_deel_it_assignments.collection_shipment_public_id} ;;
    fields: [
      fact_deel_it_assignments.product_name,
      fact_deel_it_assignments.product_category,
      fact_deel_it_assignments.product_brand,
      fact_deel_it_assignments.item_ownership,
      fact_deel_it_assignments.supplier_name,
      fact_deel_it_assignments.assigned_user_country_is_core,
      fact_deel_it_assignments.status,
      fact_deel_it_assignments.item_id,
      fact_deel_it_assignments.public_item_id,
      fact_deel_it_assignments.user_id,
      fact_deel_it_assignments.organization_id,
      fact_deel_it_assignments.organization_name, 
      fact_deel_it_assignments.collection_reason
    ]
  }
}

explore: fact_deel_it_collections {
  view_label: "» Deel IT Collections"
}

explore: fact_deel_it_contract_addons {
  view_label: "» Deel IT Contract Addons"
}

explore: fact_deel_it_contracts {
  view_label: "» Deel IT Contracts"
}

explore: fact_deel_it_deliveries {
  view_label: "» Deel IT Deliveries"
}

explore: fact_deel_it_inspections {
  view_label: "» Deel IT Inspections"
}

explore: fact_deel_it_inventory_daily {
  view_label: "» Deel IT Inventory Daily"
}

explore: fact_deel_it_invoice_entries {
  label: "Deel IT Invoice Line Items"
  view_label: "» Deel IT Invoice Entries"
  description: "Explore for all invoice line entries, enriched with invoice payment info and organization statuses"


  join: fact_deel_it_invoices {
    view_label: "Deel IT Invoices"

    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_deel_it_invoice_entries.invoice_id} = ${fact_deel_it_invoices.id} ;;
    fields: [
      fact_deel_it_invoices.paid_on_time,
      fact_deel_it_invoices.paid_on_date,
      fact_deel_it_invoices.paid_on_week,
      fact_deel_it_invoices.paid_on_month,
      fact_deel_it_invoice_entries.payment_method,
      fact_deel_it_invoices.count_payment_methods,
      fact_deel_it_invoices.payment_terms,
      fact_deel_it_invoices.payment_terms_in_days,
      fact_deel_it_invoices.age_in_days,
      fact_deel_it_invoices.age_in_months,
      fact_deel_it_invoices.days_overdue,
      fact_deel_it_invoices.days_to_receive_payment,
      fact_deel_it_invoices.due_date_date,
      fact_deel_it_invoices.due_date_time,
      fact_deel_it_invoices.due_date_week,
      fact_deel_it_invoices.due_date_month,
      fact_deel_it_invoices.days_overdue,
      fact_deel_it_invoices.overdue_on_time,
      fact_deel_it_invoices.overdue_on_date,
      fact_deel_it_invoices.overdue_on_week,
      fact_deel_it_invoices.overdue_on_month,
      fact_deel_it_invoices.was_paid_late
    ]
  }

  join: fact_deel_it_organizations {
    view_label: "Deel IT Organizations (on Hofy Admin)"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_deel_it_invoice_entries.organization_id} = ${fact_deel_it_organizations.hofy_organization_id};;
    fields: [
      fact_deel_it_organizations.deel_organization_uuid,
      fact_deel_it_organizations.is_deel_it_ready,
      fact_deel_it_organizations.is_deel,
      fact_deel_it_organizations.deel_last_updated_at,
      fact_deel_it_organizations.first_terms_and_conditions_name,
      fact_deel_it_organizations.latest_terms_and_conditions_name
    ]
  }

  join: dim_organization {
    from: dim_organization
    view_label: "Deel Organizations (on Deel Admin)"
    type: left_outer
    relationship: one_to_one # opting one to one here as there are unique non null tests on the base Deel IT org table for Org ID
    sql_on: ${fact_deel_it_organizations.deel_organization_uuid} = ${dim_organization.organization_uuid} ;;
    fields: [
      company_name,
      deel_it_status,
      is_deel_it_enabled,
      organization_id,
      organization_uuid,
      account_id,
      dim_organization.deel_it_activated_at_raw,
      dim_organization.deel_it_activated_at_date,
      dim_organization.deel_it_activated_at_week,
      dim_organization.deel_it_activated_at_month
    ]
  }
}

explore: fact_deel_it_invoices {
  view_label: "» Deel IT Invoices"
}

explore: fact_deel_it_items {
  view_label: "» Deel IT Items"
}

explore: fact_deel_it_new_user_equip_rate {
  view_label: "» Deel IT New User Equip Rate"
}

explore: fact_deel_it_order_items {
  view_label: "» Deel IT Order Items"
  description: "Explore for all Deel IT order items with organization tier information at the time of the order"

  join: dim_deel_it_organizations_tiers {
    from: dim_deel_it_organizations_tiers
    view_label: "Deel IT Organization Tiers"
    type: left_outer
    relationship: many_to_one
    # Many order items can belong to one tier period. Each order item's created_date falls within exactly one validity period.
    # The date range logic ensures each order item matches only the tier period that was active when the order item was placed.
    # For currently active periods (valid_to IS NULL), we use next month's date for flexibility in handling future orders.
    sql_on: ${fact_deel_it_order_items.organization_id} = ${dim_deel_it_organizations_tiers.organization_id} 
      AND ${fact_deel_it_order_items.created_at_date} >= ${dim_deel_it_organizations_tiers.valid_from_date}
      AND ${fact_deel_it_order_items.created_at_date} <= COALESCE(${dim_deel_it_organizations_tiers.valid_to_date}, DATEADD(month, 1, CURRENT_DATE())) ;;
    fields: [
      dim_deel_it_organizations_tiers.organization_tier,
      dim_deel_it_organizations_tiers.valid_from_date,
      dim_deel_it_organizations_tiers.valid_to_date,
      dim_deel_it_organizations_tiers.monthly_seat_price_amount,
      dim_deel_it_organizations_tiers.paid_seats,
      dim_deel_it_organizations_tiers.is_current_tier_status,
      dim_deel_it_organizations_tiers.is_paid_tier,
      dim_deel_it_organizations_tiers.is_free_tier
    ]
  }
}

explore: fact_deel_it_orders {
  view_label: "» Deel IT Orders"
}

explore: fact_deel_it_product_hardware_policies {
  view_label: "» Deel IT Product Hardware Policies"
}

explore: fact_deel_it_purchase_contracts {
  view_label: "» Deel IT Purchase Contracts"
}

explore: fact_deel_it_purchase_order_items {
  view_label: "» Deel IT Purchase Order Items"
}

explore: fact_deel_it_purchase_orders {
  view_label: "» Deel IT Purchase Orders"
}

explore: fact_deel_it_rental_contracts {
  view_label: "» Deel IT Rental Contracts"
}

explore: fact_deel_it_request_items {
  view_label: "» Deel IT Request Items"
}

explore: fact_deel_it_requests {
  view_label: "» Deel IT Requests"
}


explore: fact_deel_it_saas_subscriptions {
  view_label: "» Deel IT Saas Subscriptions"
}

explore: fact_deel_it_service_uptake {
  view_label: "» Deel IT Service Uptake"
}

explore: fact_deel_it_shipments {
  view_label: "» Deel IT Shipments"
}

explore: fact_deel_it_storage_assignments {
  view_label: "» Deel IT Storage Assignments"
}

explore: fact_deel_it_suppliers {
  view_label: "» Deel IT Suppliers"
}

explore: fact_deel_it_variants {
  view_label: "» Deel IT Variants"
}

explore: fact_deel_it_organizations {
  view_label: "» Deel IT Organizations (on Hofy Admin)"
  description: "Explore for all legacy Hofy Organizations, joined with Deel IT Organizations when their UUIDs match"

  join: dim_deel_it_organizations_tiers {
    from: dim_deel_it_organizations_tiers
    view_label: "Deel IT Organization Tiers (Current Status Only)"
    type: left_outer
    relationship: one_to_one
    # Join only to the current tier status (valid_to IS NULL) to create a 1:1 relationship.
    # This ensures each organization has at most one current tier record, making it easier
    # to analyze current organization status without historical tier changes.
    sql_on: ${fact_deel_it_organizations.hofy_organization_id} = ${dim_deel_it_organizations_tiers.organization_id} 
      AND ${dim_deel_it_organizations_tiers.valid_to_date} IS NULL ;;
    fields: [
      dim_deel_it_organizations_tiers.organization_tier,
      dim_deel_it_organizations_tiers.valid_from_date,
      dim_deel_it_organizations_tiers.valid_to_date,
      dim_deel_it_organizations_tiers.contract_id,
      dim_deel_it_organizations_tiers.monthly_seat_price_amount,
      dim_deel_it_organizations_tiers.paid_seats,
      dim_deel_it_organizations_tiers.is_current_tier_status,
      dim_deel_it_organizations_tiers.is_paid_tier,
      dim_deel_it_organizations_tiers.is_free_tier
    ]
  }

  join: dim_organization {
    from: dim_organization
    view_label: "Deel Organizations (on Deel Admin)"
    type: left_outer
    relationship: one_to_one # opting one to one here as there are unique non null tests on the base Deel IT org table for Org ID
    sql_on: ${fact_deel_it_organizations.deel_organization_uuid} = ${dim_organization.organization_uuid} ;;
    fields: [
      dim_organization.company_name,
      dim_organization.deel_it_status,
      dim_organization.is_deel_it_enabled,
      dim_organization.organization_id,
      dim_organization.organization_uuid,
      dim_organization.account_id,
      dim_organization.deel_it_activated_at_raw,
      dim_organization.deel_it_activated_at_date,
      dim_organization.deel_it_activated_at_week,
      dim_organization.deel_it_activated_at_month,
      dim_organization.deel_it_csm_owner,
      dim_organization.deel_it_csm_email,
      dim_organization.deel_it_sdr_owner,
      dim_organization.deel_it_solutions_consultant
    ]
  }

  join: fact_integrations {
    from: fact_integrations
    view_label: "Fact integrations"
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_deel_it_organizations.deel_organization_uuid} = ${fact_integrations.organization_uuid};;
    fields: [
      fact_integrations.integration_id,
      fact_integrations.integration_name,
      fact_integrations.integration_category,
      fact_integrations.integration_built_by,
      fact_integrations.is_activated,
      fact_integrations.is_deleted,
      fact_integrations.count_integration,
      fact_integrations.count_deleted_integration,
      fact_integrations.count_integration_category,
      fact_integrations.integration_activated_at_time,
      fact_integrations.integration_activated_at_date,
      fact_integrations.integration_activated_at_week,
      fact_integrations.integration_activated_at_month,
      fact_integrations.integration_activated_at_year,
      fact_integrations.integration_connected_at_time,
      fact_integrations.integration_connected_at_date,
      fact_integrations.integration_connected_at_week,
      fact_integrations.integration_connected_at_month,
      fact_integrations.integration_connected_at_year,
      fact_integrations.integration_deleted_at_time,
      fact_integrations.integration_deleted_at_date,
      fact_integrations.integration_deleted_at_week,
      fact_integrations.integration_deleted_at_month,
      fact_integrations.integration_deleted_at_year ]
  }
}
