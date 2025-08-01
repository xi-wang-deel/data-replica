view: fact_deel_it_items {
  sql_table_name:
   -- if dev -- dev_analytics.deel_it.fact_deel_it_items
   -- if prod -- analytics.deel_it.fact_deel_it_items
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Alcan S' ;;
## Created date:10/23/24;;
## Updated date:03/27/25;;
## Description:'Mart of every physical item that Deel IT platform knows about, whether it was procured by us or procured by someone else, whether we own it or someone else does. Tells us about where the item is, where it cam from, what contract it's currently on and meta data about the item itself.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: assigned_organization_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/organizations/{{value}}/details](https://admin.app.hofy.com/organizations/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.assigned_organization_id ;;
    description: "The ID of the organization of the user to whom this item is currently assigned."
  }

  dimension: assigned_user_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/users/{{value}}/details](https://admin.app.hofy.com/users/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.assigned_user_id ;;
    description: "The ID of the user currently in possession of this item. Null if in our warehouse."
  }

  dimension: assigned_warehouse_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.assigned_warehouse_id ;;
    description: "The ID of the warehouse where this item is currently stored. Null if with a user."
  }

  dimension: hofy_subsidiary_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.hofy_subsidiary_id ;;
    description: "The ID of the hofy legal entity that owners this item (null if customer owned)."
  }

  dimension: id {
    primary_key: yes
    type: string
    label: "Item ID (PK)"
    html: <a href="[https://admin.app.hofy.com/items/item/{{value}}](https://admin.app.hofy.com/items/item/{{value}})" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    group_label: "IDs"
    sql: ${TABLE}.id ;;
    description: "Unique ID for each item"
  }

  dimension: initial_warehouse_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.initial_warehouse_id ;;
    description: "ID for the first warehouse this item ever visited, typically before it was sent to its first user."
  }

  dimension: latest_active_contract_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/contracts/{{value}}/details](https://admin.app.hofy.com/contracts/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.latest_active_contract_id ;;
    description: "The current active contract for this item. Not null only if it is currently with or on it's way to the user."
  }

  dimension: latest_contract_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/contracts/{{value}}/details](https://admin.app.hofy.com/contracts/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.latest_contract_id ;;
    description: "The contract_id on which this item was most recently assigned. Includes ended contracts."
  }

  dimension: procured_by_hofy_subsidiary_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.procured_by_hofy_subsidiary_id ;;
    description: "ID for the hofy legal entity that procured this item."
  }

  dimension: procured_to_warehouse_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.procured_to_warehouse_id ;;
    description: "The warehouse we said we wanted it shipped to when we procured it. Null if drop shipped."
  }

  dimension: public_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.public_id ;;
    description: "Public version of ID used in admin panel."
  }

  dimension: purchase_order_item_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.purchase_order_item_id ;;
    description: "Links to the purchase order item for more info about procurement of this item"
  }

  dimension: supplier_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.supplier_id ;;
    description: "FK for the supplier that Deel bought the item from"
  }

  dimension: variant_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.variant_id ;;
    description: "The variant ID for this item"
  }

  dimension: assigned_hofy_warehouse_bin_identifier {
    type: string
    group_label: "Location"
    sql: ${TABLE}.assigned_hofy_warehouse_bin_identifier ;;
    description: "If currently in the warehouse, which Bin is it in."
  }

  dimension: assigned_organization_name {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.assigned_organization_name ;;
    description: "The name of the organization to which currently assigned."
  }

  dimension: assigned_user_country_code {
    type: string
    group_label: "User"
    sql: ${TABLE}.assigned_user_country_code ;;
    description: "The country code of the user to which the item is assigned. Based on user declared home address, not shipping address."
  }

  dimension: assigned_user_country_name {
    type: string
    group_label: "User"
    sql: ${TABLE}.assigned_user_country_name ;;
    description: "The country name of the user to which the item is assigned. Based on user declared home address, not shipping address."
  }

  dimension: assigned_user_region {
    type: string
    group_label: "User"
    sql: ${TABLE}.assigned_user_region ;;
    description: "The geographic region of the user to which the item is assigned. Based on user declared home address, not shipping address."
  }

  dimension: assigned_warehouse_country_code {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.assigned_warehouse_country_code ;;
    description: "The country code of the warehouse where this item is currently located."
  }

  dimension: assigned_warehouse_country_name {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.assigned_warehouse_country_name ;;
    description: "The country name of the warehouse where this item is currently located."
  }

  dimension: assigned_warehouse_name {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.assigned_warehouse_name ;;
    description: "Name of the warehouse where this item is currently located."
  }

  dimension: assigned_warehouse_type {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.assigned_warehouse_type ;;
    description: "Type of warehouse where this item is currently assigned. Can be main or partner."
  }

  dimension: barcodes {
    type: string
    group_label: "Item"
    sql: ${TABLE}.barcodes ;;
    description: "Barcode identifier for the item, if available."
  }

  dimension: clearance_quote_currency {
    type: string
    group_label: "Valuation"
    sql: ${TABLE}.clearance_quote_currency ;;
    description: "Quoted currency to clear the item. Null if we havent got a quote for it."
  }

  dimension: clearance_value_currency {
    type: string
    group_label: "Valuation"
    sql: ${TABLE}.clearance_value_currency ;;
    description: "Received currency to clear the item. Null if we havent sold it."
  }

  dimension: current_item_grade {
    type: string
    group_label: "Inspection"
    sql: ${TABLE}.current_item_grade ;;
    description: "The latest value we have for te items grade. New means a brand new item, then after that we have grades A through F for the condition of the item such as missing pwoer adapters, broken keyboards and so on. This grade indicates potentially reassignment for the item and indicates the resale value."
  }

  dimension: hofy_subsidiary_located_in {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.hofy_subsidiary_located_in ;;
    description: "The country code for the hofy subsidiary that owns this item."
  }

  dimension: hofy_subsidiary_name {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.hofy_subsidiary_name ;;
    description: "The name for the hofy subsidiary that owns this item."
  }

  dimension: initial_warehouse_name {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.initial_warehouse_name ;;
    description: "The name of the warehouse that this item first passed through, typically after procurement and before sending to the first user."
  }

  dimension: item_location {
    type: string
    group_label: "Location"
    sql: ${TABLE}.item_location ;;
    description: "Country code where this item is currently located based on last shipped to address. Used in computing US state level tax liabilities."
  }

  dimension: last_delivered_to_country_code {
    type: string
    group_label: "Location"
    sql: ${TABLE}.last_delivered_to_country_code ;;
    description: "Country code where this item was last delivered."
  }

  dimension: last_delivered_to_country_state {
    type: string
    group_label: "Location"
    sql: ${TABLE}.last_delivered_to_country_state ;;
    description: "State where this item was last delivered. Typically used for USA deliveries."
  }

  dimension: latest_active_contract_type {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.latest_active_contract_type ;;
    description: "Type of contract this item was most recently on, null if that contract is no longer active."
  }

  dimension: latest_contract_type {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.latest_contract_type ;;
    description: "Type of contract this item was most recently on - purchase, rental or management."
  }

  dimension: is_device_locked {
    type: yesno
    group_label: "Inspection"
    sql: ${TABLE}.is_device_locked ;;
    description: "Boolean field that checks if device is locked"
  }

  dimension: latest_inspection_activation_lock_removal_status {
    type: string
    group_label: "Inspection"
    sql: ${TABLE}.latest_inspection_activation_lock_removal_status ;;
    description: "When this item was last inspected, had the activation lock been removed."
  }

  dimension: latest_inspection_damage_note {
    type: string
    group_label: "Inspection"
    sql: ${TABLE}.latest_inspection_damage_note ;;
    description: "Free hand damage notes from last item inspection."
  }

  dimension: latest_inspection_damanged_parts {
    type: string
    group_label: "Inspection"
    sql: ${TABLE}.latest_inspection_damanged_parts ;;
    description: "List of damaged parts from latest inspection."
  }

  dimension: latest_inspection_damanged_parts_note {
    type: string
    group_label: "Inspection"
    sql: ${TABLE}.latest_inspection_damanged_parts_note ;;
    description: "Free hand damage notes per part from latest inspection."
  }

  dimension: latest_inspection_device_check_status {
    type: string
    group_label: "Inspection"
    sql: ${TABLE}.latest_inspection_device_check_status ;;
    description: "Overall status on latest inspection check (have we completed all the sub checks)."
  }

  dimension: latest_inspection_item_grade {
    type: string
    group_label: "Inspection"
    sql: ${TABLE}.latest_inspection_item_grade ;;
    description: "The quality grading of the item the last time it was inspected. This is different from the current_item_grade if either it hasnt been inspected yet, or if it was manually updated after its most recent inspection. Items that are reconditioned and sent out to a new user often have this state - they arrive back with us missing a power adapter and get a D grade on inspection, then the warehouse team out a new adapter in the box and manually update the grade to A."
  }

  dimension: latest_inspection_missing_parts {
    type: string
    group_label: "Inspection"
    sql: ${TABLE}.latest_inspection_missing_parts ;;
    description: "Which parts the item was missing at its most recent inspection (if any)"
  }

  dimension: latest_inspection_missing_parts_note {
    type: string
    group_label: "Inspection"
    sql: ${TABLE}.latest_inspection_missing_parts_note ;;
    description: "Free hand notes for any missing parts at most recent inspection."
  }

  dimension: latest_inspection_org_mdm_removal_status {
    type: string
    group_label: "Inspection"
    sql: ${TABLE}.latest_inspection_org_mdm_removal_status ;;
    description: "MDM software remove status from most recent inspection (MDM must be removed before device can be reused)."
  }

  dimension: latest_inspection_user_account_removal_status {
    type: string
    group_label: "Inspection"
    sql: ${TABLE}.latest_inspection_user_account_removal_status ;;
    description: "Whether the user account has been wiped at the most recent inspection."
  }

  dimension: manufacturer_part_code {
    type: string
    group_label: "Item"
    sql: ${TABLE}.manufacturer_part_code ;;
    description: "Freehand coding for listing custom configs on the item. Typically used to denote high spec machines with the string CTO."
  }

  dimension: origin {
    type: string
    group_label: "Item"
    sql: ${TABLE}.origin ;;
    description: "If this item was uploaded by an organization (not procured through us) then uploaded, else the type of contract it was originally bought for. Use to identify candidates for clearance."
  }

  dimension: ownership {
    type: string
    group_label: "Item"
    sql: ${TABLE}.ownership ;;
    description: "Either hofy or organization. Where organization this means the customer has purchased the item and owns it outright."
  }

  dimension: parent_product_category {
    type: string
    group_label: "Item"
    sql: ${TABLE}.parent_product_category ;;
    description: "The top level category of the product"
  }

  dimension: procured_by_hofy_subsidiary_name {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.procured_by_hofy_subsidiary_name ;;
    description: "The name of the hofy legal entity that originally procured this device."
  }

  dimension: procured_to_warehouse_name {
    type: string
    group_label: "Warehouse"
    sql: ${TABLE}.procured_to_warehouse_name ;;
    description: "The name of the warehouse to which this item was initially procured."
  }

  dimension: product_brand {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_brand ;;
    description: "Brand name of the product."
  }

  dimension: product_brand_top_20 {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_brand_top_20 ;;
    description: "Brand name of the product if in the top 20 selling brands, otherwise Other. Used in visualisation layer."
  }

  dimension: product_category {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_category ;;
    description: "The category for the product from which this variant is descended"
  }

  dimension: product_name {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_name ;;
    description: "Product name for this item"
  }

  dimension: serial_number {
    type: string
    group_label: "Item"
    sql: ${TABLE}.serial_number ;;
    description: "Serial number for the device if exists. Can be reverse engineered to get product metadata in some cases, depending on manufacturer."
  }

  dimension: sku {
    type: string
    group_label: "Item"
    sql: ${TABLE}.sku ;;
    description: "SKU code (variant level)"
  }

  dimension: status {
    type: string
    group_label: "Item"
    sql: ${TABLE}.status ;;
    description: "Current status of the item - whether still active or not"
  }

  dimension: supplier_name {
    type: string
    group_label: "Item"
    sql: ${TABLE}.supplier_name ;;
    description: "Name of the supplier that we bought this item from"
  }

  dimension: supplier_name_top_20 {
    type: string
    group_label: "Item"
    sql: ${TABLE}.supplier_name_top_20 ;;
    description: "Name of the supplier that we bought this item from IF in the top 20 of suppliers, else Other. Used in visualisation layer."
  }

  dimension: uploaded_by {
    type: string
    group_label: "Item"
    sql: ${TABLE}.uploaded_by ;;
    description: "Who originally uploaded this item to the platform (e.g. hofy employee in the warehouse)."
  }

  dimension: valuation_current_value_currency {
    type: string
    group_label: "Valuation"
    sql: ${TABLE}.valuation_current_value_currency ;;
    description: "Currency for the current accounting estimate for this items value. Used for fixed asset and inventory calculation."
  }

  dimension: valuation_initial_cost_currency {
    type: string
    group_label: "Valuation"
    sql: ${TABLE}.valuation_initial_cost_currency ;;
    description: "Currency used to buy this item from our supplier"
  }

  dimension: valuation_initial_cost_source {
    type: string
    group_label: "Valuation"
    sql: ${TABLE}.valuation_initial_cost_source ;;
    description: "How we know how much we originally paid for this item. Typically from purchase order. Sometimes estimated because we dont know how much we paid for it."
  }

  dimension: clearance_quote_amount {
    type: number
    group_label: "Valuation"
    sql: ${TABLE}.clearance_quote_amount ;;
    description: "Quoted amount to clear the item. Null if we havent got a quote for it."
  }

  dimension: clearance_value_amount {
    type: number
    group_label: "Valuation"
    sql: ${TABLE}.clearance_value_amount ;;
    description: "Received amount to clear the item. Null if we havent sold it."
  }

  dimension: valuation_current_value_amount {
    type: number
    group_label: "Valuation"
    sql: ${TABLE}.valuation_current_value_amount ;;
    description: "Current accounting estimate for this items value. Used for fixed asset and inventory calculation."
  }

  dimension: valuation_current_value_amount_gbp {
    type: number
    group_label: "Valuation"
    sql: ${TABLE}.valuation_current_value_amount_gbp ;;
    description: "Current accounting estimate for this items value in GBP. Used for fixed asset and inventory calculation."
  }

  dimension: valuation_current_value_amount_usd {
    type: number
    group_label: "Valuation"
    sql: ${TABLE}.valuation_current_value_amount_usd ;;
    description: "Current accounting estimate for this items value in USD. Used for fixed asset and inventory calculation."
  }

  dimension: valuation_initial_cost_amount {
    type: number
    group_label: "Valuation"
    sql: ${TABLE}.valuation_initial_cost_amount ;;
    description: "How much we paid to buy this item from our supplier"
  }

  dimension: valuation_initial_cost_amount_gbp {
    type: number
    group_label: "Valuation"
    sql: ${TABLE}.valuation_initial_cost_amount_gbp ;;
    description: "How much we paid to buy this item from our supplier in GBP"
  }

  dimension: valuation_initial_cost_amount_usd {
    type: number
    group_label: "Valuation"
    sql: ${TABLE}.valuation_initial_cost_amount_usd ;;
    description: "How much we paid to buy this item from our supplier in USD"
  }
  
  dimension: assigned_user_country_is_core {
    type: yesno
    group_label: "User"
    sql: ${TABLE}.assigned_user_country_is_core ;;
    description: "Whether the country code of the user to which the item is assigned is in a Core Region. Based on user declared home address, not shipping address."
  }

  dimension: assigned_warehouse_is_in_core_country {
    type: yesno
    group_label: "Warehouse"
    sql: ${TABLE}.assigned_warehouse_is_in_core_country ;;
    description: "Whether the country of the warehouse where this item is currently located is in a Core Region."
  }

  dimension: is_at_hofy_warehouse {
    type: yesno
    group_label: "Location"
    sql: ${TABLE}.is_at_hofy_warehouse ;;
    description: "Boolean to say whether this item is currently as a hofy warehouse."
  }

  dimension: is_at_main_hofy_warehouse {
    type: yesno
    group_label: "Location"
    sql: ${TABLE}.is_at_main_hofy_warehouse ;;
    description: "Boolean to say whether this item is currently as one of our three main hofy warehouses."
  }

  dimension: is_at_warehouse {
    type: yesno
    group_label: "Location"
    sql: ${TABLE}.is_at_warehouse ;;
    description: "Boolean to say whether this item is currently in a warehouse."
  }

  dimension: is_dropship {
    type: yesno
    group_label: "Contract"
    sql: ${TABLE}.is_dropship ;;
    description: "Whether this item was dropshipped to the first user."
  }

  dimension: is_latest_rental_contract_ended {
    type: yesno
    group_label: "Contract"
    sql: ${TABLE}.is_latest_rental_contract_ended ;;
    description: "Was this item on a rental contract that has now ended (and has not been reused)."
  }

  dimension: is_on_active_contract {
    type: yesno
    group_label: "Contract"
    sql: ${TABLE}.is_on_active_contract ;;
    description: "Is this item currently on an active contract."
  }

  dimension: latest_inspection_is_missing_original_packaging {
    type: yesno
    group_label: "Inspection"
    sql: ${TABLE}.latest_inspection_is_missing_original_packaging ;;
    description: "Whether the item was missing its original packaging at the most recent inspection."
  }

  dimension: is_dlm_enrolled {
    type: yesno
    label : "Is DLM enrolled"
    group_label: "DLM"
    sql: ${TABLE}.is_dlm_enrolled;;
    description: "Boolean indicating whether the device is currently enrolled in DLM."
  }

  dimension: dlm_enrollment_subcontract_type {
    type: string
    label : "DLM Subcontract Type"
    group_label: "DLM"
    sql: ${TABLE}.dlm_enrollment_subcontract_type ;;
    description: "Whether this device went straight to DLM, or was on a rental / purchase contract first."
  }

  dimension: dlm_enrollment_initial_duration {
    type: number
    label: "DLM Initial Contract Duration"
    group_label: "DLM"
    sql: ${TABLE}.dlm_enrollment_initial_duration;;
    description: "How many months it was initially enrolled for."
  }

  dimension: dlm_remaining_months {
    type: number
    label: "DLM Contracted Months Remaining"
    group_label: "DLM"
    sql: ${TABLE}.dlm_remaining_months;;
    description: "How many months left on the DLM enrollment, zero if gone over. "
  }

  dimension: device_age_months {
    type: number
    label: "Device age in months"
    group_label: "DLM"
    sql: ${TABLE}.dlm_remaining_months;;
    description: "Age of the device, including if it was enrolled straight to DLM."
  }

  dimension: usable_in_store_and_reuse {
    type: yesno
    group_label: "Contract"
    sql: ${TABLE}.usable_in_store_and_reuse ;;
    description: "Whether this item is eligible for store and reuse scheme."
  }

  dimension: billing_entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.billing_entity_id;;
    description: "The id of the billing entity that this item is assigned to. This is useful for delineating whether an item is billed under a different entity but the same organization."
  }

  dimension: billing_entity_name {
    type: string
    group_label: "Item"
    sql: ${TABLE}.billing_entity_name;;
    description: "The name of the billing entity that this item is assigned to. This is useful for delineating whether an item is billed under a different entity but the same organization."
  }

  dimension: variant_style { 
    type: string 
    group_label: "Item" 
    sql: ${TABLE}.variant_style;; 
    description: "The variant style for this device, if applicable. Usually applies to laptops." 
  }

  dimension: os { 
    type: string 
    group_label: "Item" 
    sql: ${TABLE}.os;; 
    description: "The operating system for this device, if applicable." 
  }

  dimension: is_byod_item {
    type: yesno
    group_label: "Item"
    sql: ${TABLE}.is_byod_item ;;
    description: "Boolean indicating whether this item is a Bring Your Own Device (BYOD) item."
  }

  dimension_group: dlm_enrollment_date {
    type: time
    group_label: "DLM"
    label: "DLM Enrollment Date "
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.dlm_enrollment_date ;;
    description: "First date the item was enrolled in DLM.."
  }

  dimension_group: created_at {
    type: time
    label: "Created "
    group_label: "Item"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "When the item was entered into our database. Not to be trusted."
  }

  dimension_group: last_delivered_on {
    type: time
    label: "Last Delivered "
    group_label: "Contract"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_delivered_on ;;
    description: "Date when this item was last delivered anywhere."
  }

  dimension_group: latest_inspection_activation_lock_removal_status_updated_at {
    type: time
    label: "Latest Inspection Activation Lock Removal Status Updated "
    group_label: "Inspection"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.latest_inspection_activation_lock_removal_status_updated_at ;;
    description: "Date we last checked whether this item had the activation lock removed."
  }

  dimension_group: latest_inspection_device_check_status_updated_at {
    type: time
    group_label: "Inspection"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.latest_inspection_device_check_status_updated_at ;;
    description: "Date we last did anything on the item checks."
  }

  dimension_group: latest_inspection_org_mdm_removal_status_updated_at {
    type: time
    label: "Latest Inspection Org MDM Removal Status Updated "
    group_label: "Inspection"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.latest_inspection_org_mdm_removal_status_updated_at ;;
    description: "Date we last checked whether this item had the MDM removed."
  }

  dimension_group: latest_inspection_user_account_removal_status_updated_at {
    type: time
    label: "Latest Inspection User Account Removal Status Updated "
    group_label: "Inspection"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.latest_inspection_user_account_removal_status_updated_at ;;
    description: "Date we last checked whether this item had the user account removed."
  }

  dimension_group: purchased_at {
    type: time
    label: "Purchased "
    group_label: "Contract"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.purchased_at ;;
    description: "The date the customer purchased the item. For items procured from hofy its the date it arrived, and for items bought by the customer its the date of purchase on the invoice"
  }

  dimension_group: received_on {
    type: time
    label: "Received "
    group_label: "Contract"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.received_on ;;
    description: "When Deel first received this item from our supplier"
  }

  dimension_group: updated_at {
    type: time
    label: "Updated "
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "When the system record for this item was last updated. Not to be trusted, can be touched by non-data-changing system processes."
  }

  dimension: asset_tracker_organization_id {
  type: string
  group_label: "Asset Tracker"
  sql: ${TABLE}.asset_tracker_organization_id ;;
  description: "organization id for asset tracker"
}

dimension: asset_tracker_organization_name {
  type: string
  group_label: "Asset Tracker"
  sql: ${TABLE}.asset_tracker_organization_name ;;
  description: "organization name for asset tracker"
}

dimension: asset_tracker_purchase_value_currency {
  type: string
  group_label: "Asset Tracker"
  sql: ${TABLE}.asset_tracker_purchase_value_currency ;;
  description: "currency used for the asset purchase value"
}

dimension: asset_tracker_purchase_value_amount {
  type: string
  group_label: "Asset Tracker"
  sql: ${TABLE}.asset_tracker_purchase_value_amount ;;
  description: "purchase value amount of the asset"
}
# same issues with these timestamp being parsed as string. Need to fix format in dbt before they can be used as time dimension_groups
dimension: asset_tracker_uploaded_at {
  type: string
  group_label: "Asset Tracker"
  sql: ${TABLE}.asset_tracker_uploaded_at ;;
  description: "timestamp when the asset record was uploaded to the tracker"
}

dimension: asset_tracker_purchased_at {
  type: string
  group_label: "Asset Tracker"
  sql: ${TABLE}.asset_tracker_purchased_at ;;
  description: "date when the asset was purchased"
}

dimension: asset_tracker_end_of_life_on {
  type: string
  group_label: "Asset Tracker"
  sql: ${TABLE}.asset_tracker_end_of_life_on ;;
  description: "expected end-of-life date for the asset"
}


#}

}
