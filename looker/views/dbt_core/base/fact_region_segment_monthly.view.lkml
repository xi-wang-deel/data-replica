view: fact_region_segment_monthly {

  fields_hidden_by_default: yes
  sql_table_name:
   -- if dev -- dev_analytics.dbt_core.fact_region_segment_monthly
   -- if prod -- analytics.dbt_core.fact_region_segment_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PETTER_PREMBERG' ;;
## Created date:06/11/24;;
## Updated date:06/11/24;;
## Description:;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

  dimension_group: reporting {
    type: time
    timeframes: [month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."REPORTING_MONTH" ;;
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}."PRIMARY_PRODUCT_CODE" ;;
  }

  dimension: region {
    type: string
    sql: ${TABLE}."REGION" ;;
    description: "Region the country is in, as defined by the RevOps team  "
  }

  dimension: segment {
    type: string
    sql: ${TABLE}."SEGMENT" ;;
    description: "CS Client Segmentation of an account, based on a mix of metrics like customer size and revenue contribution"
  }

  dimension: sub_region {
    type: string
    sql: ${TABLE}."SUB_REGION" ;;
    description: "Sub-region the country is in, as defined by the RevOps team  "
  }

  dimension: unique_key {
    hidden: yes
    primary_key: yes
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  dimension: business_unit {
    type: string
    sql: ${TABLE}."BUSINESS_UNIT" ;;
  }

  ##################
  #----MEASURES----#
  ##################

  measure: accounts_marketing_qualified {
    group_label: "Accounts"
    type: sum
    sql: ${TABLE}."ACCOUNTS_MARKETING_QUALIFIED" ;;
    description: "Number of Marketing Qualified accounts, who have shown interest in Deel by interacting with our advertising program"
  }

  measure: accounts_sales_ready {
    group_label: "Accounts"
    type: sum
    sql: ${TABLE}."ACCOUNTS_SALES_READY" ;;
    description: "Number of accounts deemed ready for our Sales team to start working"
  }

  measure: accounts_sales_working {
    group_label: "Accounts"
    type: sum
    sql: ${TABLE}."ACCOUNTS_SALES_WORKING" ;;
    description: "Number of accounts our Sales team has begun working on"
  }

  measure: opportunities_ae_closed_won {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_AE_CLOSED_WON" ;;
    description: "Number of New Business opportunities that have been Closed Won. New Business is based on the opportunity type in Salesforce   "
  }

  measure: opportunities_ae_sales_qualified {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_AE_SALES_QUALIFIED" ;;
    description: "Number of New Business opportunities sales qualified by our Partner horseman lead sources "
  }

  measure: opportunities_closed_won {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_CLOSED_WON" ;;
  }

  measure: opportunities_closed {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_CLOSED" ;;
  }

  measure: opportunities_cross_sell_closed_won {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_CROSS_SELL_CLOSED_WON" ;;
  }

  measure: opportunities_cross_sell_sales_qualified {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_CROSS_SELL_SALES_QUALIFIED" ;;
    description: "Number of Cross-sell opportunities that have been Sales Qualified by our sales team. Cross-sell in this context refers to
    a new opportunity for an existing account that has not had a previous Closed Won opportunity for the same primary product   "
  }

  measure: opportunities_marketing_closed_won {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_MARKETING_CLOSED_WON" ;;
    description: "Number of Closed Won New Business opportunities qualified by our Marketing horseman lead sources "
  }

  measure: opportunities_marketing_sales_qualified {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_MARKETING_SALES_QUALIFIED" ;;
    description: "Number of New Business opportunities sales qualified by our Marketing horseman lead sources "
  }

  measure: opportunities_new_business_closed_won {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_NEW_BUSINESS_CLOSED_WON" ;;
    description: "Number of New Business opportunities that have been Closed Won. New Business is based on the opportunity type in Salesforce   "
  }

  measure: opportunities_new_business_sales_qualified {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_NEW_BUSINESS_SALES_QUALIFIED" ;;
    description: "Number of New Business opportunities that have been Sales Qualified by our sales team. New Business is based on the opportunity
    type in Salesforce   "
  }

  measure: opportunities_partner_closed_won {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_PARTNER_CLOSED_WON" ;;
    description: "Number of Closed Won New Business opportunities qualified by our Partner horseman lead sources "
  }

  measure: opportunities_partner_sales_qualified {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_PARTNER_SALES_QUALIFIED" ;;
  }

  measure: opportunities_sales_qualified {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_SALES_QUALIFIED" ;;
    description: "Number of New Business opportunities that have been Sales Qualified by our sales team. New Business is based on the opportunity
    type in Salesforce   "
  }

  measure: opportunities_sdr_closed_won {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_SDR_CLOSED_WON" ;;
    description: "Number of Closed Won New Business opportunities qualified by our SDR horseman lead sources "
  }

  measure: opportunities_sdr_sales_qualified {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_SDR_SALES_QUALIFIED" ;;
    description: "Number of New Business opportunities sales qualified by our SDR horseman lead sources "
  }

  measure: opportunities_upsell_closed_won {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_UPSELL_CLOSED_WON" ;;
    description: "Number of Upsell opportunities that have been Closed Won. Upsell in this context means that the account has had a previous
    Closed Won opportunity for the same primary product   "
  }

  measure: opportunities_new_business_closed {
    group_label: "Opportunities Closed"
    type: sum
    sql: ${TABLE}.opportunities_new_business_closed ;;
    description: ""
  }

  measure: opportunities_upsell_sales_qualified {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_UPSELL_SALES_QUALIFIED" ;;
    description: "Number of Upsell opportunities that have been Sales Qualified by our sales team. Upsell in this context means that the account
    has had a previous Closed Won opportunity for the same primary product   "
  }


  measure: opportunities_upsell_closed {
    type: sum
    sql: ${TABLE}.opportunities_upsell_closed ;;
    description: ""
  }

  measure: opportunities_cross_sell_closed {
    type: sum
    sql: ${TABLE}.opportunities_cross_sell_closed ;;
    description: ""
  }

  measure: opportunities_marketing_closed {
    type: sum
    sql: ${TABLE}.opportunities_marketing_closed ;;
    description: ""
  }

  measure: opportunities_ae_closed {
    type: sum
    sql: ${TABLE}.opportunities_ae_closed ;;
    description: ""
  }

  measure: opportunities_sdr_closed {
    type: sum
    sql: ${TABLE}.opportunities_sdr_closed ;;
    description: ""
  }

  measure: opportunities_partner_closed {
    type: sum
    sql: ${TABLE}.opportunities_partner_closed ;;
    description: ""
  }

  measure: opportunities_new_business_marketing_sales_qualified {
    type: sum
    sql: ${TABLE}.opportunities_new_business_marketing_sales_qualified ;;
    description: ""
  }

  measure: opportunities_new_business_marketing_closed_won {
    type: sum
    sql: ${TABLE}.opportunities_new_business_marketing_closed_won ;;
    description: ""
  }

  measure: opportunities_new_business_ae_sales_qualified {
    type: sum
    sql: ${TABLE}.opportunities_new_business_ae_sales_qualified ;;
    description: ""
  }

  measure: opportunities_new_business_ae_closed {
    type: sum
    sql: ${TABLE}.opportunities_new_business_ae_closed ;;
    description: ""
  }

  measure: opportunities_new_business_ae_closed_won {
    type: sum
    sql: ${TABLE}.opportunities_new_business_ae_closed_won ;;
    description: ""
  }

  measure: opportunities_new_business_sdr_sales_qualified {
    type: sum
    sql: ${TABLE}.opportunities_new_business_sdr_sales_qualified ;;
    description: ""
  }

  measure: opportunities_new_business_sdr_closed {
    type: sum
    sql: ${TABLE}.opportunities_new_business_sdr_closed ;;
    description: ""
  }

  measure: opportunities_new_business_sdr_closed_won {
    type: sum
    sql: ${TABLE}.opportunities_new_business_sdr_closed_won ;;
    description: ""
  }

  measure: opportunities_new_business_partner_sales_qualified {
    type: sum
    sql: ${TABLE}.opportunities_new_business_partner_sales_qualified ;;
    description: ""
  }

  measure: opportunities_new_business_partner_closed {
    type: sum
    sql: ${TABLE}.opportunities_new_business_partner_closed ;;
    description: ""
  }

  measure: opportunities_new_business_partner_closed_won {
    type: sum
    sql: ${TABLE}.opportunities_new_business_partner_closed_won ;;
    description: ""
  }

  measure: opportunities_existing_business_marketing_sales_qualified {
    type: sum
    sql: ${TABLE}.opportunities_existing_business_marketing_sales_qualified ;;
    description: ""
  }


  measure: opportunities_existing_business_marketing_closed_won {
    type: sum
    sql: ${TABLE}.opportunities_existing_business_marketing_closed_won ;;
    description: ""
  }

  measure: opportunities_existing_business_ae_sales_qualified {
    type: sum
    sql: ${TABLE}.opportunities_existing_business_ae_sales_qualified ;;
    description: ""
  }

  measure: opportunities_existing_business_ae_closed_won {
    type: sum
    sql: ${TABLE}.opportunities_existing_business_ae_closed_won ;;
    description: ""
  }

  measure: opportunities_existing_business_sdr_sales_qualified {
    type: sum
    sql: ${TABLE}.opportunities_existing_business_sdr_sales_qualified ;;
    description: ""
  }

  measure: opportunities_existing_business_sdr_closed_won {
    type: sum
    sql: ${TABLE}.opportunities_existing_business_sdr_closed_won ;;
    description: ""
  }

  measure: opportunities_existing_business_partner_sales_qualified {
    type: sum
    sql: ${TABLE}.opportunities_existing_business_partner_sales_qualified ;;
    description: ""
  }

  measure: opportunities_existing_business_partner_closed_won {
    type: sum
    sql: ${TABLE}.opportunities_existing_business_partner_closed_won ;;
    description: ""
  }




}
