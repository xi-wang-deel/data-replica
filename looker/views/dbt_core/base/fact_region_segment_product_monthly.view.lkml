view: fact_region_segment_product_monthly {
  sql_table_name:
   -- if dev -- analytics.dbt_core.fact_region_segment_product_monthly
   -- if prod -- analytics.dbt_core.fact_region_segment_product_monthly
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
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  dimension: business_unit {
    type: string
    sql: ${TABLE}."BUSINESS_UNIT" ;;
  }

  dimension: has_product {
    hidden: yes
    type: yesno
    sql: {% if primary_product_code._is_selected or primary_product_code._is_filtered or business_unit._is_selected or business_unit._is_filtered %}
          true
        {% else %}
          false
        {% endif %} ;;
  }

  ##################
  #----MEASURES----#
  ##################

  measure: accounts_marketing_qualified_non_additive {
    hidden: yes
    group_label: "Accounts"
    type: sum
    sql: ${TABLE}."ACCOUNTS_MARKETING_QUALIFIED" ;;
    description: "Number of Marketing Qualified accounts, who have shown interest in Deel by interacting with our advertising program"
  }

  measure: accounts_sales_ready_non_additive {
    hidden: yes
    group_label: "Accounts"
    type: sum
    sql: ${TABLE}."ACCOUNTS_SALES_READY" ;;
    description: "Number of accounts deemed ready for our Sales team to start working"
  }

  measure: accounts_sales_working_non_additive {
    hidden: yes
    group_label: "Accounts"
    type: sum
    sql: ${TABLE}."ACCOUNTS_SALES_WORKING" ;;
    description: "Number of accounts our Sales team has begun working on"
  }

  measure: active_organizations {
    group_label: "Organizations"
    type: sum
    sql: ${TABLE}."ACTIVE_ORGANIZATIONS" ;;
    description: "Count of distinct organizations in a given month with either revenue above 0 or contracts active above 0"
  }

  measure: ae_active {
    group_label: "Headcount"
    type: sum
    sql: ${TABLE}."AE_ACTIVE" ;;
  }

  measure: ae_ramped {
    group_label: "Headcount"
    type: sum
    sql: ${TABLE}."AE_RAMPED" ;;
  }

  measure: contracts_active {
    group_label: "Contracts"
    type: sum
    sql: ${TABLE}."CONTRACTS_ACTIVE_MONTHLY" ;;
    description: "Distinct count of contracts active for an organization in a given month. This is captured across all contract types and based on a contracts activation and deactivation dates."
  }

  measure: contracts_new {
    group_label: "Contracts"
    type: sum
    sql: ${TABLE}."CONTRACTS_NEW_MONTHLY" ;;
    description: "Distinct count of new contracts for an organization in a given month. This is across all contract types. New is defined as a contract within the same calendar month as activation."
  }

  measure: contracts_revenue_contributing {
    group_label: "Contracts"
    type: sum
    sql: ${TABLE}."CONTRACTS_REVENUE_CONTRIBUTING" ;;
    description: "Number of contracts that have revenue attributed in given time period. This accounts for revenue from ALL streams."
  }

  measure: gwc_active {
    group_label: "Headcount"
    type: sum
    sql: ${TABLE}."GWC_ACTIVE" ;;
  }

  measure: gwc_ramped {
    group_label: "Headcount"
    type: sum
    sql: ${TABLE}."GWC_RAMPED" ;;
  }

  measure: expected_mrr_closed_won {
    group_label: "Expected MRR Closed Won"
    label: "$ eMRR Closed Won"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_CLOSED_WON" ;;
    description: "Expected MRR for opportunities that have been Closed Won   "
    value_format_name: usd_0
  }

  measure: expected_mrr_cross_sell_closed_won {
    group_label: "Expected MRR Closed Won"
    label: "$ x-Sell eMRR Closed Won"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_CROSS_SELL_CLOSED_WON" ;;
    description: "Expected MRR for Cross-sell opportunities that have been Closed Won by our sales team. Cross-sell in this context refers to
    a new opportunity for an existing account that has not had a previous Closed Won opportunity for the same primary product   "
    value_format_name: usd_0
  }

  measure: expected_mrr_cross_sell_sales_qualified {
    group_label: "Expected MRR Sales Qualified"
    label: "$ x-Sell eMRR Sales Qualified"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_CROSS_SELL_SALES_QUALIFIED" ;;
    description: "MRR for Cross-sell opportunities that have been Sales Qualified by our sales team. Cross-sell in this context refers to
    a new opportunity for an existing account that has not had a previous Closed Won opportunity for the same primary product   "
    value_format_name: usd_0
  }

  measure: expected_mrr_new_business_closed_won {
    group_label: "Expected MRR Closed Won"
    label: "$ NewBiz eMRR Closed Won"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_NEW_BUSINESS_CLOSED_WON" ;;
    value_format_name: usd_0
  }

  measure: expected_mrr_new_business_sales_qualified {
    group_label: "Expected MRR Sales Qualified"
    label: "$ NewBiz eMRR Sales Qualified"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_NEW_BUSINESS_SALES_QUALIFIED" ;;
    description: "Expected MRR for New Business opportunities that have been Sales Qualified by our sales team. New Business is based on the opportunity
    type in Salesforce   "
    value_format_name: usd_0
  }

  measure: expected_mrr_sales_qualified {
    group_label: "Expected MRR Sales Qualified"
    label: "$ eMRR Sales Qualfied"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_SALES_QUALIFIED" ;;
    description: "MRR for opportunities that have been Sales Qualified by our sales team   "
    value_format_name: usd_0
  }

  measure: expected_mrr_marketing_sales_qualified {
    group_label: "Expected MRR Sales Qualified"
    label: "$ eMRR Sales Qualfied - Marketing"
    type: sum
    sql: ${TABLE}.expected_mrr_marketing_sales_qualified ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_ae_sales_qualified {
    group_label: "Expected MRR Sales Qualified"
    label: "$ eMRR Sales Qualfied - AE"
    type: sum
    sql: ${TABLE}.expected_mrr_ae_sales_qualified ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_sdr_sales_qualified {
    group_label: "Expected MRR Sales Qualified"
    label: "$ eMRR Sales Qualfied - SDR"
    type: sum
    sql: ${TABLE}.expected_mrr_sdr_sales_qualified ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_partner_sales_qualified {
    group_label: "Expected MRR Sales Qualified"
    label: "$ eMRR Sales Qualfied - Partner"
    type: sum
    sql: ${TABLE}.expected_mrr_partner_sales_qualified ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_upsell_closed_won {
    group_label: "Expected MRR Closed Won"
    label: "$ Upsell eMRR Closed Won"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_UPSELL_CLOSED_WON" ;;
    description: "ARR for Upsell opportunities that have been Closed Won by our sales team. Upsell in this context means that the account
    has had a previous Closed Won opportunity for the same primary product   "
    value_format_name: usd_0
  }

  measure: expected_mrr_upsell_sales_qualified {
    group_label: "Expected MRR Sales Qualified"
    label: "$ Upsell eMRR Sales Qualified"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_UPSELL_SALES_QUALIFIED" ;;
    description: "ARR for Upsell opportunities that have been Sales Qualified by our sales team. Upsell in this context means that the account
    has had a previous Closed Won opportunity for the same primary product   "
    value_format_name: usd_0
  }

  measure: expected_mrr_marketing_closed_won {
    group_label: "Expected MRR Closed Won"
    label: "$ eMRR Closed Won - Marketing"
    type: sum
    sql: ${TABLE}.expected_mrr_marketing_closed_won ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_ae_closed_won {
    group_label: "Expected MRR Closed Won"
    label: "$ eMRR Closed Won - AE"
    type: sum
    sql: ${TABLE}.expected_mrr_ae_closed_won ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_sdr_closed_won {
    group_label: "Expected MRR Closed Won"
    label: "$ eMRR Closed Won - SDR"
    type: sum
    sql: ${TABLE}.expected_mrr_sdr_closed_won ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_partner_closed_won {
    group_label: "Expected MRR Closed Won"
    label: "$ eMRR Closed Won - Partner"
    type: sum
    sql: ${TABLE}.expected_mrr_partner_closed_won ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_new_business_marketing_closed_won {
    group_label: "Expected MRR Closed Won"
    label: "$ NewBiz eMRR CW - Marketing"
    type: sum
    sql: ${TABLE}.expected_mrr_new_business_marketing_closed_won ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_existing_business_marketing_closed_won {
    group_label: "Expected MRR Closed Won"
    label: "$ ExistingBiz eMRR CW - Marketing"
    type: sum
    sql: ${TABLE}.expected_mrr_existing_business_marketing_closed_won ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_new_business_ae_closed_won {
    group_label: "Expected MRR Closed Won"
    label: "$ NewBiz eMRR CW - AE"
    type: sum
    sql: ${TABLE}.expected_mrr_new_business_ae_closed_won ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_existing_business_ae_closed_won {
    group_label: "Expected MRR Closed Won"
    label: "$ ExistingBiz eMRR CW - AE"
    type: sum
    sql: ${TABLE}.expected_mrr_existing_business_ae_closed_won ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_new_business_sdr_closed_won {
    group_label: "Expected MRR Closed Won"
    label: "$ NewBiz eMRR CW - SDR"
    type: sum
    sql: ${TABLE}.expected_mrr_new_business_sdr_closed_won ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_existing_business_sdr_closed_won {
    group_label: "Expected MRR Closed Won"
    label: "$ ExistingBiz eMRR CW - SDR"
    type: sum
    sql: ${TABLE}.expected_mrr_existing_business_sdr_closed_won ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_new_business_partner_closed_won {
    group_label: "Expected MRR Closed Won"
    label: "$ NewBiz eMRR CW - Partner"
    type: sum
    sql: ${TABLE}.expected_mrr_new_business_partner_closed_won ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_existing_business_partner_closed_won {
    group_label: "Expected MRR Closed Won"
    label: "$ ExistingBiz eMRR CW - Partner"
    type: sum
    sql: ${TABLE}.expected_mrr_existing_business_partner_closed_won ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_new_business_marketing_sales_qualified {
    group_label: "Expected MRR Sales Qualified"
    label: "$ NewBiz eMRR SQ - Marketing"
    type: sum
    sql: ${TABLE}.expected_mrr_new_business_marketing_sales_qualified ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_existing_business_marketing_sales_qualified {
    group_label: "Expected MRR Sales Qualified"
    label: "$ ExistingBiz eMRR SQ - Marketing"
    type: sum
    sql: ${TABLE}.expected_mrr_existing_business_marketing_sales_qualified ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_new_business_ae_sales_qualified {
    group_label: "Expected MRR Sales Qualified"
    label: "$ NewBiz eMRR SQ - AE"
    type: sum
    sql: ${TABLE}.expected_mrr_new_business_ae_sales_qualified ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_existing_business_ae_sales_qualified {
    group_label: "Expected MRR Sales Qualified"
    label: "$ ExistingBiz eMRR SQ - AE"
    type: sum
    sql: ${TABLE}.expected_mrr_existing_business_ae_sales_qualified ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_new_business_sdr_sales_qualified {
    group_label: "Expected MRR Sales Qualified"
    label: "$ NewBiz eMRR SQ - SDR"
    type: sum
    sql: ${TABLE}.expected_mrr_new_business_sdr_sales_qualified ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_existing_business_sdr_sales_qualified {
    group_label: "Expected MRR Sales Qualified"
    label: "$ ExistingBiz eMRR SQ - SDR"
    type: sum
    sql: ${TABLE}.expected_mrr_existing_business_sdr_sales_qualified ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_new_business_partner_sales_qualified {
    group_label: "Expected MRR Sales Qualified"
    label: "$ NewBiz eMRR SQ - Partner"
    type: sum
    sql: ${TABLE}.expected_mrr_new_business_partner_sales_qualified ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_existing_business_partner_sales_qualified {
    group_label: "Expected MRR Sales Qualified"
    label: "$ ExistingBiz eMRR SQ - Partner"
    type: sum
    sql: ${TABLE}.expected_mrr_existing_business_partner_sales_qualified ;;
    description: ""
    value_format_name: usd_0
  }

  measure: opportunities_ae_closed_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_AE_CLOSED_WON" ;;
    description: "Number of New Business opportunities that have been Closed Won. New Business is based on the opportunity type in Salesforce   "
  }

  measure: opportunities_ae_sales_qualified_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_AE_SALES_QUALIFIED" ;;
  }

  measure: opportunities_closed_won_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_CLOSED_WON" ;;
  }

  measure: opportunities_closed_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.opportunities_closed ;;
  }

  measure: opportunities_new_business_closed_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.opportunities_new_business_closed ;;
  }

  measure: opportunities_upsell_closed_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.opportunities_upsell_closed ;;
  }

  measure: opportunities_cross_sell_closed_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.opportunities_cross_sell_closed ;;
  }

  measure: opportunities_cross_sell_closed_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_CROSS_SELL_CLOSED_WON" ;;
  }

  measure: opportunities_cross_sell_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_CROSS_SELL_SALES_QUALIFIED" ;;
    description: "Number of Cross-sell opportunities that have been Sales Qualified by our sales team. Cross-sell in this context refers to
    a new opportunity for an existing account that has not had a previous Closed Won opportunity for the same primary product   "
  }

  measure: opportunities_marketing_closed_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_MARKETING_CLOSED_WON" ;;
    description: "Number of Closed Won New Business opportunities qualified by our Marketing horseman lead sources "
  }

  measure: opportunities_marketing_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_MARKETING_SALES_QUALIFIED" ;;
    description: "Number of New Business opportunities sales qualified by our Marketing horseman lead sources "
  }

  measure: opportunities_new_business_closed_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_NEW_BUSINESS_CLOSED_WON" ;;
    description: "Number of New Business opportunities that have been Closed Won. New Business is based on the opportunity type in Salesforce   "
  }

  measure: opportunities_new_business_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_NEW_BUSINESS_SALES_QUALIFIED" ;;
    description: "Number of New Business opportunities that have been Sales Qualified by our sales team. New Business is based on the opportunity
    type in Salesforce   "
  }

  measure: opportunities_partner_closed_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_PARTNER_CLOSED_WON" ;;
    description: "Number of Closed Won New Business opportunities qualified by our Partner horseman lead sources "
  }

  measure: opportunities_partner_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_PARTNER_SALES_QUALIFIED" ;;
  }

  measure: opportunities_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_SALES_QUALIFIED" ;;
    description: "Number of New Business opportunities that have been Sales Qualified by our sales team. New Business is based on the opportunity
    type in Salesforce   "
  }

  measure: opportunities_sdr_closed_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_SDR_CLOSED_WON" ;;
    description: "Number of Closed Won New Business opportunities qualified by our SDR horseman lead sources "
  }

  measure: opportunities_sdr_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_SDR_SALES_QUALIFIED" ;;
    description: "Number of New Business opportunities sales qualified by our SDR horseman lead sources "
  }

  measure: opportunities_upsell_closed_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_UPSELL_CLOSED_WON" ;;
    description: "Number of Upsell opportunities that have been Closed Won. Upsell in this context means that the account has had a previous
    Closed Won opportunity for the same primary product   "
  }

  measure: opportunities_upsell_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_UPSELL_SALES_QUALIFIED" ;;
    description: "Number of Upsell opportunities that have been Sales Qualified by our sales team. Upsell in this context means that the account
    has had a previous Closed Won opportunity for the same primary product   "
  }

  measure: opportunities_new_business_marketing_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.opportunities_new_business_marketing_sales_qualified ;;
    description: "Number of Upsell opportunities that have been Closed Won. Upsell in this context means that the account has had a previous
    Closed Won opportunity for the same primary product   "
  }

  measure: opportunities_existing_business_marketing_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.opportunities_existing_business_marketing_sales_qualified ;;
    description: ""
  }

  measure: opportunities_new_business_ae_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.opportunities_new_business_ae_sales_qualified ;;
    description: ""
  }

  measure: opportunities_existing_business_ae_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.opportunities_existing_business_ae_sales_qualified ;;
    description: ""
  }

  measure: opportunities_new_business_sdr_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.opportunities_new_business_sdr_sales_qualified ;;
    description: ""
  }

  measure: opportunities_existing_business_sdr_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.opportunities_existing_business_sdr_sales_qualified ;;
    description: ""
  }

  measure: opportunities_new_business_partner_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.opportunities_new_business_partner_sales_qualified ;;
    description: ""
  }

  measure: opportunities_existing_business_partner_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.opportunities_existing_business_partner_sales_qualified ;;
    description: ""
  }

  measure: opportunities_new_business_marketing_closed_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.opportunities_new_business_marketing_closed_won ;;
    description: ""
  }

  measure: opportunities_existing_business_marketing_closed_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.opportunities_existing_business_marketing_closed_won ;;
    description: ""
  }

  measure: opportunities_new_business_ae_closed_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.opportunities_new_business_ae_closed_won ;;
    description: ""
  }

  measure: opportunities_existing_business_ae_closed_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.opportunities_existing_business_ae_closed_won ;;
    description: ""
  }

  measure: opportunities_new_business_sdr_closed_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.opportunities_new_business_sdr_closed_won ;;
    description: ""
  }

  measure: opportunities_existing_business_sdr_closed_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.opportunities_existing_business_sdr_closed_won ;;
    description: ""
  }

  measure: opportunities_new_business_partner_closed_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.opportunities_new_business_partner_closed_won ;;
    description: ""
  }

  measure: opportunities_existing_business_partner_closed_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.opportunities_existing_business_partner_closed_won ;;
    description: ""
  }

  measure: rev_contributing_organizations {
    group_label: "Organizations"
    type: sum
    sql: ${TABLE}."REV_CONTRIBUTING_ORGANIZATIONS" ;;
    description: "Count of distinct organizations in a given month with at least one contract contributing revenue"
  }

  measure: saas_revenue_usd {
    group_label: "Revenue"
    type: sum
    sql: ${TABLE}."SAAS_REVENUE_USD" ;;
    description: "Total amount of SAAS revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where is_saas = TRUE."
    value_format_name: usd_0
  }

  measure: sdr_active {
    group_label: "Headcount"
    type: sum
    sql: ${TABLE}."SDR_ACTIVE" ;;
  }

  measure: sdr_ramped {
    group_label: "Headcount"
    type: sum
    sql: ${TABLE}."SDR_RAMPED" ;;
  }

  measure: paid_marketing_cost {
    group_label: "Marketing Costs"
    label: "$ Paid Marketing Cost"
    type: sum
    sql: ${TABLE}."PAID_MARKETING_COST" ;;
    description: "Funds spent on paid marketing (platform costs only)"
    value_format_name: usd_0
  }

}
