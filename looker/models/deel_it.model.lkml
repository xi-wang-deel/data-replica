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

explore: dim_deel_it_organization_status_periods {
  view_label: "» Deel IT Organization Status Periods"
  description: "Explore organization status changes over time. Tracks changes in daily_migration_status and organization_tier to create historical periods. Each row represents a distinct period when an organization had specific status values."
}

explore: fact_deel_it_monthly_service_uptake_cohorts { 
  view_label: "» Deel IT Monthly Service Uptake Cohorts"
  description: "Explore service uptake cohorts over organization age and months. It combines organization activation dates (cohorts) with monthly service usage metrics to enable analysis of how service adoption evolves over time since organizations first became active. The model tracks total active organizations, service usage counts, and averages per month, while maintaining cohort context for retention and growth analysis" 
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
  description: "Deliveries and their statuses"

  join: fact_deel_it_shipments{
    view_label: "Deel IT Shipments"
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_deel_it_shipments.id} = ${fact_deel_it_deliveries.shipment_id} ;;
    fields: [
      fact_deel_it_shipments.courier,
      fact_deel_it_shipments.courier_reference,
      fact_deel_it_shipments.warehouse_name,
      fact_deel_it_shipments.assigned_user_name,
      fact_deel_it_shipments.backorder_on_date,
      fact_deel_it_shipments.booked_on_date,
      fact_deel_it_shipments.completed_on_date,
      fact_deel_it_shipments.created_at_date,
      fact_deel_it_shipments.estimated_availability_start_on_date,
      fact_deel_it_shipments.estimated_availability_end_on_date,
      fact_deel_it_shipments.last_shipment_tracking_update_estimated_date_of_arrival_date,
      fact_deel_it_shipments.latest_with_courier_on_date,
      fact_deel_it_shipments.scheduled_on_date,
      fact_deel_it_shipments.shipment_tracking_created_at_date,
      fact_deel_it_shipments.shipment_tracking_updated_at_date,
      fact_deel_it_shipments.shipment_class,
      fact_deel_it_shipments.last_shipment_tracking_update_message,
      fact_deel_it_shipments.from_type,
      fact_deel_it_shipments.to_type
    ]
  }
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
      fact_deel_it_organizations.status,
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

  join: dim_deel_it_organization_status_periods {
    view_label: "Deel IT Organization Status Periods"
    type: left_outer
    relationship: many_to_one
    # Join on organization_id and revenue_date falls within the validity period
    # For currently active periods (valid_to IS NULL), use current_date as the upper bound
    sql_on: ${fact_deel_it_invoice_entries.organization_id} = ${dim_deel_it_organization_status_periods.organization_id}
      AND ${fact_deel_it_invoice_entries.revenue_date_date} >= ${dim_deel_it_organization_status_periods.valid_from_month}
      AND ${fact_deel_it_invoice_entries.revenue_date_date} <= LAST_DAY(COALESCE(${dim_deel_it_organization_status_periods.valid_to_date}, CURRENT_DATE()), 'month') ;;
    fields: [
      dim_deel_it_organization_status_periods.daily_migration_status,
      dim_deel_it_organization_status_periods.organization_tier,
      dim_deel_it_organization_status_periods.organization_status,
      dim_deel_it_organization_status_periods.is_deel_it_enabled,
      dim_deel_it_organization_status_periods.is_current,
      dim_deel_it_organization_status_periods.valid_from_date,
      dim_deel_it_organization_status_periods.valid_to_date,
      dim_deel_it_organization_status_periods.monthly_seat_price_amount,
      dim_deel_it_organization_status_periods.paid_seats,
      dim_deel_it_organization_status_periods.contract_term
    ]
  }
}

explore: fact_deel_it_invoices {
  view_label: "» Deel IT Invoices"
}

explore: fact_deel_it_items {
  view_label: "» Deel IT Items"
  description: "Explore for Deel IT items"

  join: fact_deel_it_purchase_order_items {
    from: fact_deel_it_purchase_order_items
    view_label: "Deel IT Puchase Order Items"
    type: left_outer
    # One purchase order item since we can't double purchase a single item id — i.e. an item has only one origin.
    relationship: one_to_one
    sql_on: ${fact_deel_it_items.purchase_order_item_id} = ${fact_deel_it_purchase_order_items.id};;
    fields: [
      fact_deel_it_purchase_order_items.purchase_order_reference,
      fact_deel_it_purchase_order_items.status,
      fact_deel_it_purchase_order_items.supplier_name,
      fact_deel_it_purchase_order_items.hofy_subsidiary_name,
      fact_deel_it_purchase_order_items.warehouse_id,
      fact_deel_it_purchase_order_items.warehouse_name,
      fact_deel_it_purchase_order_items.warehouse_country_name,
      fact_deel_it_purchase_order_items.warehouse_country_region,
      fact_deel_it_purchase_order_items.is_main_hofy_warehouse,
      fact_deel_it_purchase_order_items.is_warehouse_in_core_country,
      fact_deel_it_purchase_order_items.receipt_status,
      fact_deel_it_purchase_order_items.price_amount_usd,
      fact_deel_it_purchase_order_items.quantity,
      fact_deel_it_purchase_order_items.received_quantity,
      fact_deel_it_purchase_order_items.unit_price_amount_usd,
      fact_deel_it_purchase_order_items.is_dropship,
      fact_deel_it_purchase_order_items.estimated_receive_on_date,
      fact_deel_it_purchase_order_items.ordered_on_date
    ]
  }

  join: dim_deel_it_users {
    from: dim_deel_it_users
    view_label: "Deel IT users"
    type: left_outer
    relationship: one_to_one
    # one assigned user per assigned item
    sql_on: ${fact_deel_it_items.assigned_user_id} = ${dim_deel_it_users.user_id};;
    fields: [
      dim_deel_it_users.deel_hris_profile_uuid,
      dim_deel_it_users.deel_profile_uuid,
      dim_deel_it_users.country_code,
      dim_deel_it_users.country_name,
      dim_deel_it_users.work_email_address,
      dim_deel_it_users.personal_email_address,
      dim_deel_it_users.email_target,
      dim_deel_it_users.hardware_allowance_amount,
      dim_deel_it_users.hardware_allowance_currency,
      dim_deel_it_users.hardware_policy_name,
      dim_deel_it_users.organization_name,
      dim_deel_it_users.has_been_equipped,
      dim_deel_it_users.seat_policy_type,
      dim_deel_it_users.employee_start_date_date,
      dim_deel_it_users.offboarded_at_date
    ]
  }

  join: fact_deel_it_assignments {
    from: fact_deel_it_assignments
    view_label: "Deel IT Assignments"
    type: left_outer
    # if they wanna see reassignments, they'd have to use the assignments table as the first table. It's the better representation
    relationship: one_to_one
    sql_on: ${dim_deel_it_users.user_id} = ${fact_deel_it_assignments.user_id};;
    fields: [
      fact_deel_it_assignments.assignment_exception,
      fact_deel_it_assignments.assignment_notes,
      fact_deel_it_assignments.configuration_status,
      fact_deel_it_assignments.status,
      fact_deel_it_assignments.update_otd_reason,
      fact_deel_it_assignments.item_assignment_sequence,
      fact_deel_it_assignments.is_loaner,
      fact_deel_it_assignments.is_redistribution,
      fact_deel_it_assignments.is_refurbished,
      fact_deel_it_assignments.is_store_and_reuse,
      fact_deel_it_assignments.is_on_hold,
      fact_deel_it_assignments.user_name,
      fact_deel_it_assignments.created_at_date,
      fact_deel_it_assignments.delivery_pending_at_date,
      fact_deel_it_assignments.delivered_on_date,
      fact_deel_it_assignments.delivery_shipment_booked_on_date,
      fact_deel_it_assignments.delivery_shipment_completed_on_date,
      fact_deel_it_assignments.delivery_shipment_created_at_date,
      fact_deel_it_assignments.delivery_shipment_scheduled_on_date,
      fact_deel_it_assignments.delivery_shipment_with_courier_on_date,
      fact_deel_it_assignments.latest_delivery_on_date
    ]
  }
}

explore: fact_deel_it_new_user_equip_rate {
  view_label: "» Deel IT New User Equip Rate"
}

explore: fact_deel_it_order_items {
  view_label: "» Deel IT Order Items"
  description: "Explore for all Deel IT order items with organization tier information at the time of the order"

    join: dim_deel_it_organization_status_periods {
    view_label: "Deel IT Organization Status Periods"
    type: left_outer
    relationship: many_to_one
    # Many order items can belong to one tier period. Each order item's created_date falls within exactly one validity period.
    # The date range logic ensures each order item matches only the tier period that was active when the order item was placed.
    # For currently active periods (valid_to IS NULL), we use next month's date for flexibility in handling future orders.
    sql_on: ${fact_deel_it_order_items.organization_id} = ${dim_deel_it_organization_status_periods.organization_id}
      AND ${fact_deel_it_order_items.created_at_date} >= ${dim_deel_it_organization_status_periods.valid_from_date}
      AND ${fact_deel_it_order_items.created_at_date} <= COALESCE(${dim_deel_it_organization_status_periods.valid_to_date}, DATEADD(month, 1, CURRENT_DATE())) ;;
    fields: [
      dim_deel_it_organization_status_periods.daily_migration_status,
      dim_deel_it_organization_status_periods.organization_tier,
      dim_deel_it_organization_status_periods.organization_status,
      dim_deel_it_organization_status_periods.is_deel_it_enabled,
      dim_deel_it_organization_status_periods.is_current,
      dim_deel_it_organization_status_periods.valid_from_date,
      dim_deel_it_organization_status_periods.valid_to_date,
      dim_deel_it_organization_status_periods.monthly_seat_price_amount,
      dim_deel_it_organization_status_periods.paid_seats,
      dim_deel_it_organization_status_periods.contract_term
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

  join: dim_deel_it_organization_status_periods {
    view_label: "Deel IT Organization Status Periods"
    type: left_outer
    relationship: one_to_one
    # Join only to the current status (valid_to IS NULL) to create a 1:1 relationship.
    # This ensures each organization has at most one current tier record, making it easier
    # to analyze current organization status without historical tier changes.
    sql_on: ${fact_deel_it_organizations.hofy_organization_id} = ${dim_deel_it_organization_status_periods.organization_id}
      AND ${dim_deel_it_organization_status_periods.valid_to_date} IS NULL ;;
    fields: [
      dim_deel_it_organization_status_periods.daily_migration_status,
      dim_deel_it_organization_status_periods.organization_tier,
      dim_deel_it_organization_status_periods.organization_status,
      dim_deel_it_organization_status_periods.is_deel_it_enabled,
      dim_deel_it_organization_status_periods.is_current,
      dim_deel_it_organization_status_periods.valid_from_date,
      dim_deel_it_organization_status_periods.valid_to_date,
      dim_deel_it_organization_status_periods.monthly_seat_price_amount,
      dim_deel_it_organization_status_periods.paid_seats,
      dim_deel_it_organization_status_periods.contract_term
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

explore: fact_deel_it_repairs {
  view_label: "» Deel IT Repairs"
  description: "Explore for all Deel IT equipment repairs. Tracks repair requests, their status, duration, and associated items. Includes repair metrics and user/organization context for comprehensive repair analysis."
}
