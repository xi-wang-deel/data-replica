view: fact_deel_it_catalogue_daily {
  sql_table_name:
   -- if dev -- dev_analytics.deel_it.fact_deel_it_catalogue_daily
   -- if prod -- analytics.deel_it.fact_deel_it_catalogue_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'A daily view of the product catalogue available for our customers to rent or buy in each country that we operate. The history is rebuild from the logs so we can track how our offering is changing over time per geography. Note that this is the default catalogue per country, but some organization will have customizations based off of this baseline catalogue.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    group_label: "IDs"
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key for Hofy revenue data load on organization, revenue stream and date."
  }

  dimension: product_id {
    type: string
    group_label: "Product"
    html: <a href="[https://admin.app.hofy.com/products/{{value}}/detail](https://admin.app.hofy.com/products/{{value}}/detail)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.product_id ;;
    description: "ID for the product in the catalogue"
  }

  dimension: variant_id {
    type: string
    group_label: "Product"
    sql: ${TABLE}.variant_id ;;
    description: "ID for the variant in the catalogue. We think about the catalogue in terms of variants (what variants were offered on each day)"
  }

  dimension: sku {
    type: string
    group_label: "Product"
    sql: ${TABLE}.sku ;;
    description: "Stock keeping unit for the item. This is a public facing field. i.e. What is seen in the Hofy admin app. This maintains a 1:1 relationship with variant_id."
  }

  dimension: country {
    type: string
    group_label: "Location"
    sql: ${TABLE}.country ;;
    description: "Country for which this catalogue is valid. We offer different catalogues in different countries, in part because the customers have different needs and wants in different countries, and because we varying supply chains."
  }

  dimension: country_region {
    type: string
    group_label: "Location"
    sql: ${TABLE}.country_region ;;
    description: "Region the country is in. For e.g. Ireland or Germany would be EEA."
  }

  dimension: is_core_country {
    type: string
    group_label: "Location"
    sql: ${TABLE}.is_core_country ;;
    description: "Is a core country boolean. Typically, this is a place where we have a warehouse, which for now, are serving the core countries within the EEA, UK, and US."
  }

  dimension: product_brand {
    type: string
    group_label: "Product"
    sql: ${TABLE}.product_brand ;;
    description: "The brand of the product available"
  }

  dimension: product_category {
    type: string
    group_label: "Product"
    sql: ${TABLE}.product_category ;;
    description: "The catalogue of the product available"
  }

  dimension: product_name {
    type: string
    group_label: "Product"
    sql: ${TABLE}.product_name ;;
    description: "The name of the product available"
  }

  dimension: product_tier {
    type: string
    group_label: "Product"
    sql: ${TABLE}.product_tier ;;
    description: "The tier of the product available. We offer products at low medium and high tiers. So an Apple mac book pro would be high tier while a cheaper windows laptop might be low tier."
  }

  dimension_group: date_day {
    type: time
    label: "Catalogue Available "
    group_label: "Time"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.date_day ;;
    description: "Date on which this catalogue was available. We compute the available catalogue for each day for each country."
  }

#}

}
