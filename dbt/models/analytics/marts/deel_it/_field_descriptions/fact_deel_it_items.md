# fact_deel_it_items

{% docs fact_deel_it_items__assigned_organization_id %}
The ID of the organization of the user to whom this item is currently assigned.
{% enddocs %}

{% docs fact_deel_it_items__assigned_user_id %}
The ID of the user currently in possession of this item. Null if in our warehouse.
{% enddocs %}

{% docs fact_deel_it_items__assigned_warehouse_id %}
The ID of the warehouse where this item is currently stored. Null if with a user.
{% enddocs %}

{% docs fact_deel_it_items__hofy_subsidiary_id %}
The ID of the hofy legal entity that owners this item (null if customer owned).
{% enddocs %}

{% docs fact_deel_it_items__id %}
Unique ID for each item
{% enddocs %}

{% docs fact_deel_it_items__initial_warehouse_id %}
ID for the first warehouse this item ever visited, typically before it was sent to its first user.
{% enddocs %}

{% docs fact_deel_it_items__latest_active_contract_id %}
The current active contract for this item. Not null only if it is currently with or on it's way to the user.
{% enddocs %}

{% docs fact_deel_it_items__latest_contract_id %}
The contract_id on which this item was most recently assigned. Includes ended contracts.
{% enddocs %}

{% docs fact_deel_it_items__procured_by_hofy_subsidiary_id %}
ID for the hofy legal entity that procured this item.
{% enddocs %}

{% docs fact_deel_it_items__procured_to_warehouse_id %}
The warehouse we said we wanted it shipped to when we procured it. Null if drop shipped.
{% enddocs %}

{% docs fact_deel_it_items__public_id %}
Public version of ID used in admin panel.
{% enddocs %}

{% docs fact_deel_it_items__purchase_order_item_id %}
Links to the purchase order item for more info about procurement of this item
{% enddocs %}

{% docs fact_deel_it_items__supplier_id %}
FK for the supplier that Deel bought the item from
{% enddocs %}

{% docs fact_deel_it_items__variant_id %}
The variant ID for this item
{% enddocs %}

{% docs fact_deel_it_items__assigned_hofy_warehouse_bin_identifier %}
If currently in the warehouse, which Bin is it in.
{% enddocs %}

{% docs fact_deel_it_items__assigned_organization_name %}
The name of the organization to which currently assigned.
{% enddocs %}

{% docs fact_deel_it_items__assigned_user_country_code %}
The country code of the user to which the item is assigned. Based on user declared home address, not shipping address.
{% enddocs %}

{% docs fact_deel_it_items__assigned_user_country_is_core %}
Whether the country code of the user to which the item is assigned is in a Core Region. Based on user declared home address, not shipping address.
{% enddocs %}

{% docs fact_deel_it_items__assigned_user_country_name %}
The country name of the user to which the item is assigned. Based on user declared home address, not shipping address.
{% enddocs %}

{% docs fact_deel_it_items__assigned_user_region %}
The geographic region of the user to which the item is assigned. Based on user declared home address, not shipping address.
{% enddocs %}

{% docs fact_deel_it_items__assigned_warehouse_country_code %}
The country code of the warehouse where this item is currently located.
{% enddocs %}

{% docs fact_deel_it_items__assigned_warehouse_country_name %}
The country name of the warehouse where this item is currently located.
{% enddocs %}

{% docs fact_deel_it_items__assigned_warehouse_is_in_core_country %}
Whether the country of the warehouse where this item is currently located is in a Core Region.
{% enddocs %}

{% docs fact_deel_it_items__assigned_warehouse_name %}
Name of the warehouse where this item is currently located.
{% enddocs %}

{% docs fact_deel_it_items__assigned_warehouse_type %}
Type of warehouse where this item is currently assigned. Can be main or partner.
{% enddocs %}

{% docs fact_deel_it_items__barcodes %}
Barcode identifier for the item, if available.
{% enddocs %}

{% docs fact_deel_it_items__clearance_quote_amount %}
Quoted amount to clear the item. Null if we havent got a quote for it.
{% enddocs %}

{% docs fact_deel_it_items__clearance_quote_currency %}
Quoted currency to clear the item. Null if we havent got a quote for it.
{% enddocs %}

{% docs fact_deel_it_items__clearance_value_amount %}
Received amount to clear the item. Null if we havent sold it.
{% enddocs %}

{% docs fact_deel_it_items__clearance_value_currency %}
Received currency to clear the item. Null if we havent sold it.
{% enddocs %}

{% docs fact_deel_it_items__current_item_grade %}
The latest value we have for te items grade. New means a brand new item, then after that we have grades A through F for the condition of the item such as missing pwoer adapters, broken keyboards and so on. This grade indicates potentially reassignment for the item and indicates the resale value.
{% enddocs %}

{% docs fact_deel_it_items__hofy_subsidiary_located_in %}
The country code for the hofy subsidiary that owns this item.
{% enddocs %}

{% docs fact_deel_it_items__hofy_subsidiary_name %}
The name for the hofy subsidiary that owns this item.
{% enddocs %}

{% docs fact_deel_it_items__initial_warehouse_name %}
The name of the warehouse that this item first passed through, typically after procurement and before sending to the first user.
{% enddocs %}

{% docs fact_deel_it_items__is_at_hofy_warehouse %}
Boolean to say whether this item is currently as a hofy warehouse.
{% enddocs %}

{% docs fact_deel_it_items__is_at_main_hofy_warehouse %}
Boolean to say whether this item is currently as one of our three main hofy warehouses.
{% enddocs %}

{% docs fact_deel_it_items__is_at_warehouse %}
Boolean to say whether this item is currently in a warehouse.
{% enddocs %}

{% docs fact_deel_it_items__is_dropship %}
Whether this item was dropshipped to the first user.
{% enddocs %}

{% docs fact_deel_it_items__is_latest_rental_contract_ended %}
Was this item on a rental contract that has now ended (and has not been reused).
{% enddocs %}

{% docs fact_deel_it_items__is_on_active_contract %}
Is this item currently on an active contract.
{% enddocs %}

{% docs fact_deel_it_items__item_location %}
Country code where this item is currently located based on last shipped to address. Used in computing US state level tax liabilities.
{% enddocs %}

{% docs fact_deel_it_items__last_delivered_on %}
Date when this item was last delivered anywhere.
{% enddocs %}

{% docs fact_deel_it_items__last_delivered_to_country_code %}
Country code where this item was last delivered.
{% enddocs %}

{% docs fact_deel_it_items__last_delivered_to_country_state %}
State where this item was last delivered. Typically used for USA deliveries.
{% enddocs %}

{% docs fact_deel_it_items__latest_active_contract_type %}
Type of contract this item was most recently on, null if that contract is no longer active.
{% enddocs %}

{% docs fact_deel_it_items__latest_contract_type %}
Type of contract this item was most recently on - purchase, rental or management.
{% enddocs %}

{% docs fact_deel_it_items__latest_inspection_activation_lock_removal_status %}
When this item was last inspected, had the activation lock been removed.
{% enddocs %}

{% docs fact_deel_it_items__latest_inspection_damage_note %}
Free hand damage notes from last item inspection.
{% enddocs %}

{% docs fact_deel_it_items__latest_inspection_damanged_parts %}
List of damaged parts from latest inspection.
{% enddocs %}

{% docs fact_deel_it_items__latest_inspection_damanged_parts_note %}
Free hand damage notes per part from latest inspection.
{% enddocs %}

{% docs fact_deel_it_items__latest_inspection_device_check_status %}
Overall status on latest inspection check (have we completed all the sub checks).
{% enddocs %}

{% docs fact_deel_it_items__latest_inspection_is_missing_original_packaging %}
Whether the item was missing its original packaging at the most recent inspection.
{% enddocs %}

{% docs fact_deel_it_items__latest_inspection_item_grade %}
The quality grading of the item the last time it was inspected. This is different from the current_item_grade if either it hasnt been inspected yet, or if it was manually updated after its most recent inspection. Items that are reconditioned and sent out to a new user often have this state - they arrive back with us missing a power adapter and get a D grade on inspection, then the warehouse team out a new adapter in the box and manually update the grade to A.
{% enddocs %}

{% docs fact_deel_it_items__latest_inspection_missing_parts %}
Which parts the item was missing at its most recent inspection (if any)
{% enddocs %}

{% docs fact_deel_it_items__latest_inspection_missing_parts_note %}
Free hand notes for any missing parts at most recent inspection.
{% enddocs %}

{% docs fact_deel_it_items__latest_inspection_org_mdm_removal_status %}
MDM software remove status from most recent inspection (MDM must be removed before device can be reused).
{% enddocs %}

{% docs fact_deel_it_items__latest_inspection_user_account_removal_status %}
Whether the user account has been wiped at the most recent inspection.
{% enddocs %}

{% docs fact_deel_it_items__manufacturer_part_code %}
Freehand coding for listing custom configs on the item. Typically used to denote high spec machines with the string CTO.
{% enddocs %}

{% docs fact_deel_it_items__origin %}
If this item was uploaded by an organization (not procured through us) then uploaded, else the type of contract it was originally bought for. Use to identify candidates for clearance.
{% enddocs %}

{% docs fact_deel_it_items__ownership %}
Either hofy or organization. Where organization this means the customer has purchased the item and owns it outright.
{% enddocs %}

{% docs fact_deel_it_items__parent_product_category %}
The top level category of the product
{% enddocs %}

{% docs fact_deel_it_items__procured_by_hofy_subsidiary_name %}
The name of the hofy legal entity that originally procured this device.
{% enddocs %}

{% docs fact_deel_it_items__procured_to_warehouse_name %}
The name of the warehouse to which this item was initially procured.
{% enddocs %}

{% docs fact_deel_it_items__product_brand %}
Brand name of the product.
{% enddocs %}

{% docs fact_deel_it_items__product_brand_top_20 %}
Brand name of the product if in the top 20 selling brands, otherwise Other. Used in visualisation layer.
{% enddocs %}

{% docs fact_deel_it_items__product_category %}
The category for the product from which this variant is descended
{% enddocs %}

{% docs fact_deel_it_items__product_name %}
Product name for this item
{% enddocs %}

{% docs fact_deel_it_items__received_on %}
When Deel first received this item from our supplier
{% enddocs %}

{% docs fact_deel_it_items__serial_number %}
Serial number for the device if exists. Can be reverse engineered to get product metadata in some cases, depending on manufacturer.
{% enddocs %}

{% docs fact_deel_it_items__sku %}
SKU code (variant level)
{% enddocs %}

{% docs fact_deel_it_items__status %}
Current status of the item - whether still active or not
{% enddocs %}

{% docs fact_deel_it_items__supplier_name %}
Name of the supplier that we bought this item from
{% enddocs %}

{% docs fact_deel_it_items__supplier_name_top_20 %}
Name of the supplier that we bought this item from IF in the top 20 of suppliers, else Other. Used in visualisation layer.
{% enddocs %}

{% docs fact_deel_it_items__uploaded_by %}
Who originally uploaded this item to the platform (e.g. hofy employee in the warehouse).
{% enddocs %}

{% docs fact_deel_it_items__usable_in_store_and_reuse %}
Whether this item is eligible for store and reuse scheme.
{% enddocs %}

{% docs fact_deel_it_items__valuation_current_value_amount %}
Current accounting estimate for this items value. Used for fixed asset and inventory calculation.
{% enddocs %}

{% docs fact_deel_it_items__valuation_current_value_amount_gbp %}
Current accounting estimate for this items value in GBP. Used for fixed asset and inventory calculation.
{% enddocs %}

{% docs fact_deel_it_items__valuation_current_value_currency %}
Currency for the current accounting estimate for this items value. Used for fixed asset and inventory calculation.
{% enddocs %}

{% docs fact_deel_it_items__valuation_initial_cost_amount %}
How much we paid to buy this item from our supplier
{% enddocs %}

{% docs fact_deel_it_items__valuation_initial_cost_amount_gbp %}
How much we paid to buy this item from our supplier in GBP
{% enddocs %}

{% docs fact_deel_it_items__valuation_initial_cost_currency %}
Currency used to buy this item from our supplier
{% enddocs %}

{% docs fact_deel_it_items__valuation_initial_cost_source %}
How we know how much we originally paid for this item. Typically from purchase order. Sometimes estimated because we dont know how much we paid for it.
{% enddocs %}

{% docs fact_deel_it_items__created_at %}
When the item was entered into our database. Not to be trusted.
{% enddocs %}

{% docs fact_deel_it_items__latest_inspection_activation_lock_removal_status_updated_at %}
Date we last checked whether this item had the activation lock removed.
{% enddocs %}

{% docs fact_deel_it_items__latest_inspection_device_check_status_updated_at %}
Date we last did anything on the item checks.
{% enddocs %}

{% docs fact_deel_it_items__latest_inspection_org_mdm_removal_status_updated_at %}
Date we last checked whether this item had the MDM removed.
{% enddocs %}

{% docs fact_deel_it_items__latest_inspection_user_account_removal_status_updated_at %}
Date we last checked whether this item had the user account removed.
{% enddocs %}

{% docs fact_deel_it_items__purchased_at %}
The date the customer purchased the item. For items procured from hofy its the date it arrived, and for items bought by the customer its the date of purchase on the invoice
{% enddocs %}

{% docs fact_deel_it_items__updated_at %}
When the system record for this item was last updated. Not to be trusted, can be touched by non-data-changing system processes.
{% enddocs %}

{% docs fact_deel_it_items__is_device_locked %}
Boolean indicating if the device is locked.
{% enddocs %}

{% docs fact_deel_it_items__is_dlm_enrolled %}
Boolean indicating whether the device is currently enrolled in DLM.
{% enddocs %}

{% docs fact_deel_it_items__dlm_enrollment_subcontract_type %}
Whether this device went straight to DLM, or was on a rental / purchase contract first.
{% enddocs %}

{% docs fact_deel_it_items__dlm_enrollment_date %}
 First date the item was enrolled in DLM.
{% enddocs %}

{% docs fact_deel_it_items__dlm_enrollment_initial_duration %}
How many months it was initially enrolled for.
{% enddocs %}

{% docs fact_deel_it_items__dlm_remaining_months %}
How many months left on the DLM enrollment, zero if gone over. 
{% enddocs %}

{% docs fact_deel_it_items__device_age_months %}
Age of the device, including if it was enrolled straight to DLM.
{% enddocs %}

{% docs fact_deel_it_items__asset_tracker_organization_id %}
organization id for asset tracker
{% enddocs %}

{% docs fact_deel_it_items__asset_tracker_organization_name %}
organization name for asset tracker
{% enddocs %}

{% docs fact_deel_it_items__asset_tracker_uploaded_at %}
timestamp when the asset record was uploaded to the tracker
{% enddocs %}

{% docs fact_deel_it_items__asset_tracker_purchased_at %}
date when the asset was purchased
{% enddocs %}

{% docs fact_deel_it_items__asset_tracker_end_of_life_on %}
expected end-of-life date for the asset
{% enddocs %}

{% docs fact_deel_it_items__asset_tracker_purchase_value_amount %}
purchase value amount of the asset
{% enddocs %}

{% docs fact_deel_it_items__asset_tracker_purchase_value_currency %}
currency used for the asset purchase value
{% enddocs %}

{% docs fact_deel_it_items__variant_style %}
The specific style or configuration of the product variant, such as color, material, or keyboard layout (e.g., US vs UK).
{% enddocs %}

{% docs fact_deel_it_items__os %}
The operating system of the device, for example, macOS, Windows.
{% enddocs %}

{% docs fact_deel_it_items__valuation_current_value_amount_usd %}
Current accounting estimate for this item's value in USD. Used for fixed asset and inventory calculation.
{% enddocs %}

{% docs fact_deel_it_items__valuation_initial_cost_amount_usd %}
How much we paid to buy this item from our supplier in USD.
{% enddocs %}

{% docs fact_deel_it_items__billing_entity_id %}
The ID of the billing entity associated with the item's contract or purchase.
{% enddocs %}

{% docs fact_deel_it_items__billing_entity_name %}
The name of the billing entity associated with the item's contract or purchase.
{% enddocs %}

{% docs fact_deel_it_items__is_byod_item %}
A boolean flag that is true if the item is bring your own device. I.e. owned and purchased by org, but managed on Deel IT
{% enddocs %}