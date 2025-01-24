view: fact_deel_it_purchase_contracts {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.fact_deel_it_purchase_contracts
   -- if prod -- analytics.deel_it.fact_deel_it_purchase_contracts
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'Customer purchase contracts for when a customer chooses to buy an item from Deel IT rather than rent it (typically for whole life cost or op-ex vs cap-ex reasons). Only every one purchase contract per contract.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: contract_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/contracts/{{value}}/details](https://admin.app.hofy.com/contracts/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.contract_id ;;
    description: "Foreign key for the contract that this purchase contract fulfils"
  }

  dimension: id {
    primary_key: yes
    type: string
    label: "Purchase Contract ID (PK)"
    group_label: "IDs"
    sql: ${TABLE}.id ;;
    description: "Primary key for this purchase contract"
  }

  dimension: variant_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.variant_id ;;
    description: "Variant ID for the item ordered by this contract"
  }

  dimension: manufacturer_part_code {
    type: string
    group_label: "Item"
    sql: ${TABLE}.manufacturer_part_code ;;
    description: "Custom field used by procurement to indicate if the item was custom order"
  }

  dimension: parent_product_category {
    type: string
    group_label: "Item"
    sql: ${TABLE}.parent_product_category ;;
    description: "Parent product category of the item ordered"
  }

  dimension: price_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.price_currency ;;
    description: "Currency for price amount"
  }

  dimension: procurement_currency {
    type: string
    group_label: "Financial"
    sql: ${TABLE}.procurement_currency ;;
    description: "Currency for procurement amount"
  }

  dimension: product_brand {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_brand ;;
    description: "Brand of the item purchased"
  }

  dimension: product_category {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_category ;;
    description: "Product category of the item purchased"
  }

  dimension: product_name {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_name ;;
    description: "Product name of the item purchased"
  }

  dimension: product_operating_system {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_operating_system ;;
    description: "Operating system of the item purchase, null if not relevant"
  }

  dimension: product_tier {
    type: string
    group_label: "Item"
    sql: ${TABLE}.product_tier ;;
    description: "Product tier of the item ordered high medium or low."
  }

  dimension: sku {
    type: string
    group_label: "Item"
    sql: ${TABLE}.sku ;;
    description: "SKU code of the item purchased"
  }

  dimension: status {
    type: string
    group_label: "Contract"
    sql: ${TABLE}.status ;;
    description: "Status of the purchase contract, can be pending or purchased"
  }

  dimension: variant_style {
    type: string
    group_label: "Item"
    sql: ${TABLE}.variant_style ;;
    description: "Style of the variant of the item ordered e.g. keyboard region country"
  }

  dimension: country_multiplier {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.country_multiplier ;;
    description: "Country multiplier used to compute the price. We charge different amounts in different countries to account for the cost of sourcing items in that country."
  }

  dimension: initial_service_addon_duration {
    type: number
    group_label: "Contract"
    sql: ${TABLE}.initial_service_addon_duration ;;
    description: "If a service addon was bought with the contract then how long in months the service addon was for at time of purchase"
  }

  dimension: latest_service_addon_duration {
    type: number
    group_label: "Contract"
    sql: ${TABLE}.latest_service_addon_duration ;;
    description: "If a service addon was bought with the contract then how long in months the service addon was for adjusted for later contract changes"
  }

  dimension: price_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.price_amount ;;
    description: "Price charged for the purchase"
  }

  dimension: procurement_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.procurement_amount ;;
    description: "How much Hofy paid to procure the item"
  }

  dimension: storefront_fee {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.storefront_fee ;;
    description: "Storefront fee charged for the purchase as a percentage of the item price"
  }

  dimension: unit_price_amount {
    type: number
    group_label: "Financial"
    sql: ${TABLE}.unit_price_amount ;;
    description: "Unit price of the item ordered. This is base price x country multiplier"
  }

  dimension_group: purchased_on {
    type: time
    label: "Purchase "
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
    sql: ${TABLE}.purchased_on ;;
    description: "Date the item was purchased"
  }

#}

}

