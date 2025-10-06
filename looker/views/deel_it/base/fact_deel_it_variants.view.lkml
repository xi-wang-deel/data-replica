view: fact_deel_it_variants {
  sql_table_name:
   -- if dev -- dev_analytics.deel_it.fact_deel_it_variants
   -- if prod -- analytics.deel_it.fact_deel_it_variants
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Alcan Sng' ;;
## Created date:23/10/24;;
## Updated date:09/07/25;;
## Description:'List of all product variants offered by Hofy. We have product categeories like laptops which break down into individual products like MacBook Air 2022 32GB, but then we further divide these into variants e.g. as before but with the UK specific keyboard. Variants are the bottom of the hierarchy and these are what customers can actually buy. They are represented by a SKU code. One SKU code could be a shelf of laptops of that spec in a warehouse. Every item we ship has a SKU code. Note that we also hold variant entries for reconditioned items and one off custom items.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: id {
    primary_key: yes
    type: string
    label: "Variant ID (PK)"
    group_label: "IDs"
    sql: ${TABLE}.id ;;
    description: "Primary key for the variant"
  }

  dimension: organization_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/organizations/{{value}}/details](https://admin.app.hofy.com/organizations/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.organization_id ;;
    description: "Foreign key for the organization. Usually null, variants can have an organization ID when we want to mark a specific item as it's own variant. This happened when we track a customers device that wasnt procured from hofy."
  }

  dimension: product_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/products/{{value}}/detail](https://admin.app.hofy.com/products/{{value}}/detail)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.product_id ;;
    description: "Foreign key for the variants product"
  }

  dimension: availability {
    type: string
    group_label: "Variant"
    sql: ${TABLE}.availability ;;
    description: "Comma separated list of countries that this variant can be rented or purchased in"
  }

  dimension: manufacturer_part_code {
    type: string
    group_label: "Product"
    sql: ${TABLE}.manufacturer_part_code ;;
    description: "Free text field used by procurement to indicate custom sourced devices"
  }

  dimension: organization_name {
    type: string
    group_label: "Supplier"
    sql: ${TABLE}.organization_name ;;
    description: "Name for the organization. Usually null, variants can have an organization name when we want to mark a specific item as it's own variant. This happened when we track a customers device that wasnt procured from hofy."
  }

  dimension: os {
    type: string
    group_label: "Product"
    sql: ${TABLE}.os ;;
    description: "Operating system for the variant, null if not applicable"
  }

  dimension: product_brand {
    type: string
    group_label: "Product"
    sql: ${TABLE}.product_brand ;;
    description: "Brand of the variant e.g. apple"
  }

  dimension: product_category {
    type: string
    group_label: "Product"
    sql: ${TABLE}.product_category ;;
    description: "Product category of the variant e.g. laptop"
  }

  dimension: product_name {
    type: string
    group_label: "Product"
    sql: ${TABLE}.product_name ;;
    description: "Product name for the variant"
  }

  dimension: product_tier {
    type: string
    group_label: "Product"
    sql: ${TABLE}.product_tier ;;
    description: "Whether the product is low (budget), medium or high (premium) tier"
  }

  dimension: parent_product_category {
    type: string
    group_label: "Product"
    sql: ${TABLE}.parent_product_category ;;
    description: "Parent product catalogue for the variant"
  }

  dimension: price_12_months_currency {
    type: string
    group_label: "Price"
    sql: ${TABLE}.price_12_months_currency ;;
    description: "Currency for price_12_months_amount"
  }

  dimension: price_24_months_currency {
    type: string
    group_label: "Price"
    sql: ${TABLE}.price_24_months_currency ;;
    description: "Currency for price_24_months_amount"
  }

  dimension: price_36_months_currency {
    type: string
    group_label: "Price"
    sql: ${TABLE}.price_36_months_currency ;;
    description: "Currency for price_36_months_amount"
  }

  dimension: price_6_months_currency {
    type: string
    group_label: "Price"
    sql: ${TABLE}.price_6_months_currency ;;
    description: "Currency for price_6_months_amount"
  }

  dimension: price_purchase_currency {
    type: string
    group_label: "Price"
    sql: ${TABLE}.price_purchase_currency ;;
    description: "Currency for price_purchase_amount"
  }

  dimension: recommended_retail_price_currency {
    type: string
    group_label: "Price"
    sql: ${TABLE}.recommended_retail_price_currency ;;
    description: "Currency for recommended_retail_price_amount"
  }

  dimension: sku {
    type: string
    group_label: "Product"
    sql: ${TABLE}.sku ;;
    description: "SKU code for the variant"
  }

  dimension: variant_style {
    type: string
    group_label: "Product"
    sql: ${TABLE}.variant_style ;;
    description: "Text to explain how this variant is different from the product. E.g. Product might be a laptop spec, this would be the keyboard regionalisation"
  }

  dimension: price_12_months_amount {
    type: number
    group_label: "Price"
    sql: ${TABLE}.price_12_months_amount ;;
    description: "Base price if rented for 12 months"
  }

  dimension: price_24_months_amount {
    type: number
    group_label: "Price"
    sql: ${TABLE}.price_24_months_amount ;;
    description: "Base price if rented for 24 months"
  }

  dimension: price_36_months_amount {
    type: number
    group_label: "Price"
    sql: ${TABLE}.price_36_months_amount ;;
    description: "Base price if rented for 36 months"
  }

  dimension: price_6_months_amount {
    type: number
    group_label: "Price"
    sql: ${TABLE}.price_6_months_amount ;;
    description: "Base price if rented for 6 months"
  }

  dimension: price_purchase_amount {
    type: number
    group_label: "Price"
    sql: ${TABLE}.price_purchase_amount ;;
    description: "Base price if purchased outright"
  }

  dimension: recommended_retail_price_amount {
    type: number
    group_label: "Price"
    sql: ${TABLE}.recommended_retail_price_amount ;;
    description: "RRP sourced from the manufacturer used as a basis for our pricing"
  }

  dimension: is_active {
    type: yesno
    group_label: "Status"
    sql: ${TABLE}.is_active ;;
    description: "Whether this variant is still live in our system"
  }

  dimension: is_commercial_catalogue {
    type: yesno
    group_label: "Status"
    sql: ${TABLE}.is_commercial_catalogue ;;
    description: "Whether this variant is in our commercial catalogue. These are the variants we offer to our customers based on their country. This is not true for customer procured devices and custom sourced items."
  }

  dimension: is_internal {
    type: yesno
    group_label: "Status"
    sql: ${TABLE}.is_internal ;;
    description: "Whether the variant is for internal system use only"
  }

  dimension: is_refurbished {
    type: yesno
    group_label: "Product"
    sql: ${TABLE}.is_refurbished ;;
    description: "Whether the variant is a refurbished version, i.e. second hand and restored by us."
  }

  dimension: product_is_active {
    type: yesno
    group_label: "Status"
    sql: ${TABLE}.product_is_active ;;
    description: "Whether the product is currently active on our system"
  }

  dimension: was_custom_sourced {
    type: yesno
    group_label: "Product"
    sql: ${TABLE}.was_custom_sourced ;;
    description: "Whether this item was custom sourced by our procurement team at the customer request"
  }

  dimension: unbundled_price_6_months_currency {
    type: string
    group_label: "Price"
    sql: ${TABLE}.unbundled_price_6_months_currency ;;
    description: "Currency for unbundled price for 6 months."
  }

  dimension: unbundled_price_6_months_amount {
    type: number
    group_label: "Price"
    sql: ${TABLE}.unbundled_price_6_months_amount ;;
    description: "Base price if rented unbundled for 6 months."
  }

  dimension: unbundled_price_12_months_currency {
    type: string
    group_label: "Price"
    sql: ${TABLE}.unbundled_price_12_months_currency ;;
    description: "Currency for unbundled price for 12 months."
  }

  dimension: unbundled_price_12_months_amount {
    type: number
    group_label: "Price"
    sql: ${TABLE}.unbundled_price_12_months_amount ;;
    description: "Base price if rented unbundled for 12 months."
  }

  dimension: unbundled_price_24_months_currency {
    type: string
    group_label: "Price"
    sql: ${TABLE}.unbundled_price_24_months_currency ;;
    description: "Currency for unbundled price for 24 months."
  }

  dimension: unbundled_price_24_months_amount {
    type: number
    group_label: "Price"
    sql: ${TABLE}.unbundled_price_24_months_amount ;;
    description: "Base price if rented unbundled for 24 months."
  }

  dimension: unbundled_price_36_months_currency {
    type: string
    group_label: "Price"
    sql: ${TABLE}.unbundled_price_36_months_currency ;;
    description: "Currency for unbundled price for 36 months."
  }

  dimension: unbundled_price_36_months_amount {
    type: number
    group_label: "Price"
    sql: ${TABLE}.unbundled_price_36_months_amount ;;
    description: "Base price if rented unbundled for 36 months."
  }

  dimension: unbundled_price_purchase_amount {
    type: number
    group_label: "Price"
    sql: ${TABLE}.unbundled_price_purchase_amount ;;
    description: "Base price if purchased unbundled"
  }

  dimension: allowed_acquisition_types {
    type: string
    group_label: "Variant"
    sql: ${TABLE}.allowed_acquisition_types ;;
    description: "List of allowed acquisition types. I.e. can they purchase this variant only, or can they rent or BYOD too."
  }

  dimension: allowed_rental_terms {
    type: string
    group_label: "Variant"
    sql: ${TABLE}.allowed_rental_terms ;;
    description: "List of rental periods that are allowed for this variant. E.g. 12 months, 24 months etc."
  }

  dimension_group: created_at {
    type: time
    label: "Created "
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
    description: "When this variant was created on our system"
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
    description: "When this variant was last updated on our system"
  }

#}

}
