view: actuals_horseman_region_segment_daily {
  sql_table_name:
   -- if dev -- dev_analytics.marketing.actuals_horseman_region_segment_daily
   -- if prod -- analytics.marketing.actuals_horseman_region_segment_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PETTER_PREMBERG' ;;
## Created date:01/01/25;;
## Updated date:01/01/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    hidden: yes
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Unique key"
  }

  dimension: reporting_date {
    type: date
    sql: ${TABLE}.reporting_date ;;
    description: ""
  }

  dimension: region {
    type: string
    sql: ${TABLE}.region ;;
    description: "Region of target - defined by RevOps team - NAM, EMEA, LATAM or APAC"
  }

  dimension: sub_region {
    type: string
    sql: ${TABLE}.sub_region ;;
    description: ""
  }

  dimension: segment {
    type: string
    sql: ${TABLE}.segment ;;
    description: "The company size segment the target is for, as a string (SMB, MM, ENT)"
  }

  dimension: sub_segment {
    type: string
    sql: ${TABLE}.sub_segment ;;
    description: ""
  }

  dimension: qualifying_source_category {
    type: string
    sql: ${TABLE}.qualifying_source_category ;;
    description: "Horseman of target - GROWTH-DIRECT, SDR-GROWTH-INFLUENCED, OUTBOUND-AE, OUTBOUND-SDR, PTNR-DIRECT, SDR-PTNR-INFLUENCED, INBOUND-PRODUCT"
  }

  dimension: qualifying_horseman {
    type: string
    sql: ${TABLE}.qualifying_horseman ;;
    description: "Horseman that qualified the opportunity, marketing, AE, SDR, partner"
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "Product included in the sales qualified opportunity (note: each opportunity can be attributed to multiple products)"
  }

  measure: opportunities_new_logo_sales_qualified {
    type: sum
    sql: ${TABLE}.opportunities_new_logo_sales_qualified ;;
    description: "Number of New Business opportunities that have been Sales Qualified by our sales team. New Business is based on the opportunity
    type in Salesforce  "
  }

  measure: opportunities_new_logo_sales_qualified_2024 {
    type: sum
    sql: ${TABLE}.opportunities_new_logo_sales_qualified_2024 ;;
    description: "Number of New Business opportunities that have been Sales Qualified by our sales team. New Business is based on the opportunity
    type in Salesforce  "
  }

  measure: opportunities_cross_sell_sales_qualified {
    type: sum
    sql: ${TABLE}.opportunities_cross_sell_sales_qualified ;;
    description: "Number of Cross-sell opportunities that have been Sales Qualified by our sales team. Cross-sell in this context refers to a new opportunity for an existing account that has not had a previous Closed Won opportunity for the same primary product   "
  }

  measure: expected_mrr_new_logo {
    type: sum
    sql: ${TABLE}.expected_mrr_new_logo ;;
    description: ""
    value_format_name: usd
  }

  measure: expected_mrr_new_logo_2024 {
    type: sum
    sql: ${TABLE}.expected_mrr_new_logo_2024 ;;
    description: ""
    value_format_name: usd
  }

  measure: expected_mrr_cross_sell {
    type: sum
    sql: ${TABLE}.expected_mrr_cross_sell ;;
    description: ""
    value_format_name: usd
  }

  measure: revenue_new_logo {
    type: sum
    sql: ${TABLE}.revenue_new_logo ;;
    description: "All Revenue when Organization Lifecycle Status is New Logo. New Logo is in the first month where a customer generates SaaS revenue for the first time or after 6 months of no SaaS revenue"
  }

  measure: revenue_cross_sell {
    type: sum
    sql: ${TABLE}.revenue_cross_sell ;;
    description: "All Revenue when Organization Lifecycle Status is Cross-Sell. Cross-Sell is in the first month where an existing customer has generated SaaS revenue in the last 6 months, but not for this primary product"
  }

  measure: organizations_new_logo {
    type: sum
    sql: ${TABLE}.organizations_new_logo ;;
    description: ""
  }

  measure: organizations_cross_sell {
    type: sum
    sql: ${TABLE}.organizations_cross_sell ;;
    description: ""
  }

#}

}
