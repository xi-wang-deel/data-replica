view: fact_deel_it_contributions_from_equipment {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.fact_deel_it_contributions_from_equipment
   -- if prod -- analytics.deel_it.fact_deel_it_contributions_from_equipment
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'Financial table showing the forecast CM1 margin per equipment contract. We update this calculation over time as we learn more about each contract such as early cancellations. We use assumptions arount processes such as repair rate to estimate the cost to us of servicing those contracts. This allows us to say - for the contracts placed today, what do we expect their CM1 margin to be once completed. Sibling table to contributions_from_services.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: billing_entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.billing_entity_id ;;
    description: "UUID for the legal entity that took out the contract"
  }

  dimension: contract_id {
    primary_key: yes
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/contracts/{{value}}/details](https://admin.app.hofy.com/contracts/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.contract_id ;;
    description: "UUID for the contract generating this contribution"
  }

  dimension: hofy_subsidiary_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.hofy_subsidiary_id ;;
    description: "UUID for the hofy legal entity selling the contract"
  }

  dimension: organization_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/organizations/{{value}}/details](https://admin.app.hofy.com/organizations/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.organization_id ;;
    description: "UUID for the customer organization"
  }

  dimension: purchase_contract_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.purchase_contract_id ;;
    description: "UUID for the purchase contract (null if not a purchase contract)"
  }

  dimension: rental_contract_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.rental_contract_id ;;
    description: "UUID for the rental contract (null if not a rental contract)"
  }

  dimension: term_and_condition_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.term_and_condition_id ;;
    description: "UUID for the terms and conditions under which this contract was taken out"
  }

  dimension: billing_entity_country_name {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.billing_entity_country_name ;;
    description: "Country name of the location of the legal entity buying the contract"
  }

  dimension: billing_entity_default_country_name {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.billing_entity_default_country_name ;;
    description: "Country name of the location of the legal entity of the parent org of that which is  buying the contract"
  }

  dimension: billing_entity_default_country_region {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.billing_entity_default_country_region ;;
    description: "Region name of the location of the legal entity of the parent org of that which is  buying the contract"
  }

  dimension: billing_entity_name {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.billing_entity_name ;;
    description: "Name of the legal entity buying the contract"
  }

  dimension: billing_entity_region {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.billing_entity_region ;;
    description: "Region name of the location of the legal entity buying the contract"
  }

  dimension: bundle_type {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.bundle_type ;;
    description: "Bundle type of the contract"
  }

  dimension: contract_item_type {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.contract_item_type ;;
    description: "Type of item in the contract"
  }

  dimension: customer_acquisition_channel_l1 {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.customer_acquisition_channel_l1 ;;
    description: "How we acquired the customer for this contribution (Inbound, Outbound, Partner, API)"
  }

  dimension: hofy_subsidiary_name {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.hofy_subsidiary_name ;;
    description: "Name of the hofy legal entity that sold the contract"
  }

  dimension: organization_name {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.organization_name ;;
    description: "Name of the organizatoin buying the contract"
  }

  dimension: parent_product_category {
    type: string
    group_label: "Product"
    sql: ${TABLE}.parent_product_category ;;
    description: "Parent product category of the item"
  }

  dimension: price_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.price_currency ;;
    description: "Currency of the price_amount"
  }

  dimension: product_brand {
    type: string
    group_label: "Product"
    sql: ${TABLE}.product_brand ;;
    description: "Brand of the item"
  }

  dimension: product_category {
    type: string
    group_label: "Product"
    sql: ${TABLE}.product_category ;;
    description: "Product category of the item"
  }

  dimension: product_name {
    type: string
    group_label: "Product"
    sql: ${TABLE}.product_name ;;
    description: "Name of the product"
  }

  dimension: product_operating_system {
    type: string
    group_label: "Product"
    sql: ${TABLE}.product_operating_system ;;
    description: "Operating system of the product"
  }

  dimension: shipment_type {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.shipment_type ;;
    description: "Type of shipment - delivery or dropship"
  }

  dimension: shipment_warehouse_type {
    type: string
    group_label: "Shipment"
    sql: ${TABLE}.shipment_warehouse_type ;;
    description: "Whether the warehouse shipping the item was hofy or partner"
  }

  dimension: sku {
    type: string
    group_label: "Product"
    sql: ${TABLE}.sku ;;
    description: "SKU code for the item"
  }

  dimension: supplier_name {
    type: string
    group_label: "Supplier"
    sql: ${TABLE}.supplier_name ;;
    description: "Name of the supplier we got the item from"
  }

  dimension: supplier_name_top_20 {
    type: string
    group_label: "Supplier"
    sql: ${TABLE}.supplier_name_top_20 ;;
    description: "Name of the supplier we got the item from limited to top 20 and other"
  }

  dimension: term_and_condition_name {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.term_and_condition_name ;;
    description: "Terms and conditions for the contract"
  }

  dimension: user_country_code {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.user_country_code ;;
    description: "Country code for the user"
  }

  dimension: user_country_name {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.user_country_name ;;
    description: "Country name for the user"
  }

  dimension: user_region {
    type: string
    group_label: "Customer"
    sql: ${TABLE}.user_region ;;
    description: "Region name for the user"
  }

  dimension: initial_term {
    type: number
    group_label: "Contract"
    sql: ${TABLE}.initial_term ;;
    description: "The term in months of the contract"
  }

  dimension: cm1_margin_gbp {
    type: number
    group_label: "Contribution"
    sql: ${TABLE}.cm1_margin_gbp ;;
    description: "CM1 margin contribution from this contract in GBP"
  }

  dimension: cm1_margin_percent {
    type: number
    group_label: "Contribution"
    sql: ${TABLE}.cm1_margin_percent ;;
    description: "CM1 margin contribution from this contract as a percentage of the total contract value"
  }

  dimension: cm1_margin_usd {
    type: number
    group_label: "Contribution"
    sql: ${TABLE}.cm1_margin_usd ;;
    description: "CM1 margin contribution from this contract in USD"
  }

  dimension: cogs_cm1_usd {
    type: number
    group_label: "COGS"
    sql: ${TABLE}.cogs_cm1_usd ;;
    description: "The Cost Of Goods Sold used in the CM1 calculation in USD"
  }

  dimension: cogs_usd_avg_other_cost {
    type: number
    group_label: "COGS"
    sql: ${TABLE}.cogs_usd_avg_other_cost ;;
    description: "COGS for the other category, mostly shipping"
  }

  dimension: cogs_usd_clearance_cost {
    type: number
    group_label: "COGS"
    sql: ${TABLE}.cogs_usd_clearance_cost ;;
    description: "COGS for clearance items - it costs us time to clear items for customers"
  }

  dimension: cogs_usd_custom_shipping {
    type: number
    group_label: "COGS"
    sql: ${TABLE}.cogs_usd_custom_shipping ;;
    description: "COGS for custom shipping"
  }

  dimension: cogs_usd_custom_sourcing {
    type: number
    group_label: "COGS"
    sql: ${TABLE}.cogs_usd_custom_sourcing ;;
    description: "COGS for customer sourcing items for our customers"
  }

  dimension: cogs_usd_end_of_contract_purchase_cost {
    type: number
    group_label: "COGS"
    sql: ${TABLE}.cogs_usd_end_of_contract_purchase_cost ;;
    description: "COGS associated with an end of contract purchase. This is a negative book keeping entry to account for the fact we no longer own an asset."
  }

  dimension: cogs_usd_expected_residual_value {
    type: number
    group_label: "COGS"
    sql: ${TABLE}.cogs_usd_expected_residual_value ;;
    description: "COGS associated with clearing a hofy owned item at the end of a rental contract. We get money in from selling the old item to a clearance company, but we balance the books by saying we lose the estimated asset value."
  }

  dimension: cogs_usd_express_shipping {
    type: number
    group_label: "COGS"
    sql: ${TABLE}.cogs_usd_express_shipping ;;
    description: "COGS of express shipping"
  }

  dimension: cogs_usd_financing_cost {
    type: number
    group_label: "COGS"
    sql: ${TABLE}.cogs_usd_financing_cost ;;
    description: "COGS for providing financing for our customers"
  }

  dimension: cogs_usd_laptop_config_cost {
    type: number
    group_label: "COGS"
    sql: ${TABLE}.cogs_usd_laptop_config_cost ;;
    description: "COGS estimate for configuring laptops before dispatch"
  }

  dimension: cogs_usd_npv_residual_value {
    type: number
    group_label: "COGS"
    sql: ${TABLE}.cogs_usd_npv_residual_value ;;
    description: "COGS entry for NPV residual, another book keeping entry to offset the residual value in an asset"
  }

  dimension: cogs_usd_other {
    type: number
    group_label: "COGS"
    sql: ${TABLE}.cogs_usd_other ;;
    description: "COGS of other category, mostly shipping"
  }

  dimension: cogs_usd_procurement_amount {
    type: number
    group_label: "COGS"
    sql: ${TABLE}.cogs_usd_procurement_amount ;;
    description: "COGS of our procurement operation"
  }

  dimension: cogs_usd_redistribution_fee {
    type: number
    group_label: "COGS"
    sql: ${TABLE}.cogs_usd_redistribution_fee ;;
    description: "COGS of redistributing items"
  }

  dimension: cogs_usd_repair {
    type: number
    group_label: "COGS"
    sql: ${TABLE}.cogs_usd_repair ;;
    description: "COGS of repairing items, estimated on a global rate"
  }

  dimension: cogs_usd_replacement {
    type: number
    group_label: "COGS"
    sql: ${TABLE}.cogs_usd_replacement ;;
    description: "COGS of replacing items, estimated on a global rate"
  }

  dimension: cogs_usd_service_cost {
    type: number
    group_label: "COGS"
    sql: ${TABLE}.cogs_usd_service_cost ;;
    description: "COGS of servicing items, estimated on a global rate"
  }

  dimension: cogs_usd_warranty_cost {
    type: number
    group_label: "COGS"
    sql: ${TABLE}.cogs_usd_warranty_cost ;;
    description: "COGS of fulfiling warranties, estimated on a global rate"
  }

  dimension: target_usd_procurement_price {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.target_usd_procurement_price ;;
    description: "The price we wanted to procure the item for (but not necessarily what we paid for it)."
  }

  dimension: tcv_discount_usd {
    type: number
    group_label: "TCV"
    sql: ${TABLE}.tcv_discount_usd ;;
    description: "TCV contribution from discount (negative) in USD"
  }

  dimension: tcv_usd {
    type: number
    group_label: "TCV"
    sql: ${TABLE}.tcv_usd ;;
    description: "Total TCV from the contract in USD"
  }

  dimension: tcv_usd_assembled_delivery {
    type: number
    group_label: "TCV"
    sql: ${TABLE}.tcv_usd_assembled_delivery ;;
    description: "TCV from charging customers for assembled delivery (mostly furniture, we dont do much of this anymore)"
  }

  dimension: tcv_usd_cancellation {
    type: number
    group_label: "TCV"
    sql: ${TABLE}.tcv_usd_cancellation ;;
    description: "TCV contributions from cancellations (negative TCV). When a contract is cancelled we dont change the original TCV value of the contract as we keep the history static. Instead we add a new, negative TCV record to implement the reduced booking value."
  }

  dimension: tcv_usd_credit_note {
    type: number
    group_label: "TCV"
    sql: ${TABLE}.tcv_usd_credit_note ;;
    description: "TCV contributions from credit notes (negative TCV)"
  }

  dimension: tcv_usd_early_rental_end {
    type: number
    group_label: "TCV"
    sql: ${TABLE}.tcv_usd_early_rental_end ;;
    description: "TCV contribution for charging customers to end rentals early"
  }

  dimension: tcv_usd_end_of_contract_purchase {
    type: number
    group_label: "TCV"
    sql: ${TABLE}.tcv_usd_end_of_contract_purchase ;;
    description: "TCV contribution for selling customers the items at the end of the rental contract"
  }

  dimension: tcv_usd_packaging {
    type: number
    group_label: "TCV"
    sql: ${TABLE}.tcv_usd_packaging ;;
    description: "In some cases we charge customers for packaging"
  }

  dimension: tcv_usd_purchase {
    type: number
    group_label: "TCV"
    sql: ${TABLE}.tcv_usd_purchase ;;
    description: "TCV contribution from purchases"
  }

  dimension: tcv_usd_rental {
    type: number
    group_label: "TCV"
    sql: ${TABLE}.tcv_usd_rental ;;
    description: "TCV contribution from rentals"
  }

  dimension: tcv_usd_service {
    type: number
    group_label: "TCV"
    sql: ${TABLE}.tcv_usd_service ;;
    description: "TCV contributions from charging customers for service addons"
  }

  dimension: tcv_usd_warranty {
    type: number
    group_label: "TCV"
    sql: ${TABLE}.tcv_usd_warranty ;;
    description: "TCV contributions from charging customers for warranty addons"
  }

  dimension: is_user_country_in_core {
    type: yesno
    group_label: "Customer"
    sql: ${TABLE}.is_user_country_in_core ;;
    description: "Whether the user is in a core country"
  }

  dimension: is_user_in_usa {
    type: yesno
    group_label: "Customer"
    sql: ${TABLE}.is_user_in_usa ;;
    description: "Whether the user is in the USA"
  }

  dimension: was_ever_assigned {
    type: yesno
    group_label: "Contract"
    sql: ${TABLE}.was_ever_assigned ;;
    description: "Whether any equipment was ever assigned to this contract"
  }

  dimension: was_ever_delivered {
    type: yesno
    group_label: "Contract"
    sql: ${TABLE}.was_ever_delivered ;;
    description: "Whether any equipment was ever delivered for this contract"
  }

  dimension_group: reporting_date {
    type: time
    label: "Reporting "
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
    sql: ${TABLE}.reporting_date ;;
    description: "The date on which the TCV and COGS for this contract were booked"
  }

#}

}

