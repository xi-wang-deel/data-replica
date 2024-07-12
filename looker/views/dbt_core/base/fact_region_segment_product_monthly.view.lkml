view: fact_region_segment_product_monthly {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_core.fact_region_segment_product_monthly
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
    timeframes: [date, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."REPORTING_MONTH" ;;
  }

  dimension_group: current {
    type: time
    hidden: yes
    timeframes: [month, quarter, year]
    convert_tz: no
    datatype: date
    sql: current_date ;;
  }

  dimension: month_diff_reporting_month_to_current_month {
    type: number
    hidden: yes
    sql: datediff(month, ${TABLE}."REPORTING_MONTH", date_trunc(month, current_date)) ;;
    description: "This dimension is used to limit retention metrics that have not yet reached the analysis time window, typically 12 months."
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

  ##################
  #----MEASURES----#
  ##################

  measure: eom_estimate_multiplier {
    group_label: "Self Service"
    type: number
    sql: case when ${reporting_month} = ${current_month}
          then 1 / ((dayofmonth(current_date) - 1) / 30.5)
          else 1 end ;;
    description: "Multiplier to bring month to date numbers to an EOM estimate. E.g. if half the month has passed, this value will be 2, meaning we can multiply this month's SQO to date by 2 to get an estimate for the full month. Will be 1 for all months up until the current one"
  }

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

  measure: active_organizations_non_additive {
    hidden: yes
    group_label: "Organizations"
    type: sum
    sql: ${TABLE}."ACTIVE_ORGANIZATIONS" ;;
    description: "Count of distinct organizations in a given month with either revenue above 0 or contracts active above 0"
  }

  measure: payable_organizations_non_additive {
    hidden: yes
    group_label: "Organizations"
    type: sum
    sql: ${TABLE}.payable_organizations ;;
  }

  measure: paid_organizations_non_additive {
    hidden: yes
    group_label: "Organizations"
    type: sum
    sql: ${TABLE}.paid_organizations ;;
  }

  measure: new_organizations_non_additive {
    hidden: yes
    group_label: "Organizations"
    type: sum
    sql: ${TABLE}.new_organizations ;;
  }

  measure: ae_active {
    group_label: "Headcount"
    label: "# Active AEs"
    type: sum
    sql: ${TABLE}."AE_ACTIVE" ;;
    value_format_name: decimal_0
  }

  measure: ae_ramped {
    group_label: "Headcount"
    label: "# Ramped AEs"
    type: sum
    sql: ${TABLE}."AE_RAMPED" ;;
    value_format_name: decimal_0
  }

  measure: contracts_active {
    group_label: "Contracts"
    label: "# Active Contracts"
    type: sum
    sql: ${TABLE}."CONTRACTS_ACTIVE_MONTHLY" ;;
    description: "Distinct count of contracts active for an organization in a given month. This is captured across all contract types and based on a contracts activation and deactivation dates."
  }

  measure: contracts_ended {
    group_label: "Contracts"
    label: "# Ended Contracts"
    type: sum
    sql: ${TABLE}."CONTRACTS_ENDED" ;;
    description: "Number of contracts that ended (is_last_day_of_work = true) for an organization in given time period."
  }

  measure: contracts_new {
    group_label: "Contracts"
    label: "# New Contracts"
    type: sum
    sql: ${TABLE}."CONTRACTS_NEW" ;;
    description: "Distinct count of new contracts (activated) for an organization in a given time period."
  }

  measure: contracts_generating_revenue {
    group_label: "Contracts"
    label: "# Contracts Generating Revenue"
    type: sum
    sql: ${TABLE}.contracts_generating_revenue ;;
    description: "Number of contracts that have revenue attributed in given time period. This accounts for revenue from ALL streams."
  }

  measure: gwc_active {
    group_label: "Headcount"
    label: "# Active GWCs"
    type: sum
    sql: ${TABLE}."GWC_ACTIVE" ;;
    value_format_name: decimal_0
  }

  measure: gwc_ramped {
    group_label: "Headcount"
    label: "# Ramped GWCs"
    type: sum
    sql: ${TABLE}."GWC_RAMPED" ;;
    value_format_name: decimal_0
  }

  measure: expected_mrr_closed_won {
    group_label: "Opportunities - MRR"
    label: "$ eMRR Closed Won"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_CLOSED_WON" ;;
    description: "Expected MRR for opportunities that have been Closed Won   "
    value_format_name: usd_0
  }

  measure: expected_mrr_cross_sell_closed_won {
    group_label: "Opportunities - MRR"
    label: "$ x-Sell eMRR Closed Won"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_CROSS_SELL_CLOSED_WON" ;;
    description: "Expected MRR for Cross-sell opportunities that have been Closed Won by our sales team. Cross-sell in this context refers to
    a new opportunity for an existing account that has not had a previous Closed Won opportunity for the same primary product   "
    value_format_name: usd_0
  }

  measure: expected_mrr_cross_sell_sales_qualified {
    group_label: "Opportunities - MRR"
    label: "$ x-Sell eMRR Sales Qualified"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_CROSS_SELL_SALES_QUALIFIED" ;;
    description: "MRR for Cross-sell opportunities that have been Sales Qualified by our sales team. Cross-sell in this context refers to
    a new opportunity for an existing account that has not had a previous Closed Won opportunity for the same primary product   "
    value_format_name: usd_0
  }

  measure: expected_mrr_new_business_closed_won {
    group_label: "Opportunities - MRR"
    label: "$ NewBiz eMRR Closed Won"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_NEW_BUSINESS_CLOSED_WON" ;;
    value_format_name: usd_0
  }

  measure: expected_mrr_new_business_sales_qualified {
    group_label: "Opportunities - MRR"
    label: "$ NewBiz eMRR Sales Qualified"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_NEW_BUSINESS_SALES_QUALIFIED" ;;
    description: "Expected MRR for New Business opportunities that have been Sales Qualified by our sales team. New Business is based on the opportunity
    type in Salesforce   "
    value_format_name: usd_0
  }

  measure: expected_mrr_sales_qualified {
    group_label: "Opportunities - MRR"
    label: "$ eMRR Sales Qualfied"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_SALES_QUALIFIED" ;;
    description: "MRR for opportunities that have been Sales Qualified by our sales team   "
    value_format_name: usd_0
  }

  measure: expected_mrr_new_business_marketing_sales_qualified {
    group_label: "Opportunities - Horsemen"
    label: "$ eMRR Sales Qualfied - Marketing"
    type: sum
    sql: ${TABLE}.expected_mrr_new_business_marketing_sales_qualified ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_new_business_ae_sales_qualified {
    group_label: "Opportunities - Horsemen"
    label: "$ eMRR Sales Qualfied - AE"
    type: sum
    sql: ${TABLE}.expected_mrr_new_business_ae_sales_qualified ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_new_business_sdr_sales_qualified {
    group_label: "Opportunities - Horsemen"
    label: "$ eMRR Sales Qualfied - SDR"
    type: sum
    sql: ${TABLE}.expected_mrr_new_business_sdr_sales_qualified ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_new_business_partner_sales_qualified {
    group_label: "Opportunities - Horsemen"
    label: "$ eMRR Sales Qualfied - Partner"
    type: sum
    sql: ${TABLE}.expected_mrr_new_business_partner_sales_qualified ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_expansion_closed_won {
    group_label: "Opportunities - MRR"
    label: "$ Expansion eMRR Closed Won"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_EXPANSION_CLOSED_WON" ;;
    description: "ARR for Expansion opportunities that have been Closed Won by our sales team. Expansion in this context means that the account
    has had a previous Closed Won opportunity for the same primary product   "
    value_format_name: usd_0
  }

  measure: expected_mrr_expansion_sales_qualified {
    group_label: "Opportunities - MRR"
    label: "$ Expansion eMRR Sales Qualified"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_EXPANSION_SALES_QUALIFIED" ;;
    description: "ARR for Expansion opportunities that have been Sales Qualified by our sales team. Expansion in this context means that the account
    has had a previous Closed Won opportunity for the same primary product   "
    value_format_name: usd_0
  }

  measure: opportunities_new_business_ae_closed_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_NEW_BUSINESS_AE_CLOSED_WON" ;;
    description: "Number of New Business opportunities that have been Closed Won. New Business is based on the opportunity type in Salesforce   "
  }

  measure: opportunities_new_business_ae_sales_qualified_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_NEW_BUSINESS_AE_SALES_QUALIFIED" ;;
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

  measure: opportunities_expansion_closed_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.opportunities_expansion_closed ;;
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

  measure: opportunities_new_business_marketing_closed_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_NEW_BUSINESS_MARKETING_CLOSED_WON" ;;
    description: "Number of Closed Won New Business opportunities qualified by our Marketing horseman lead sources "
  }

  measure: opportunities_new_business_marketing_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_NEW_BUSINESS_MARKETING_SALES_QUALIFIED" ;;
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

  measure: opportunities_new_business_partner_closed_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_NEW_BUSINESS_PARTNER_CLOSED_WON" ;;
    description: "Number of Closed Won New Business opportunities qualified by our Partner horseman lead sources "
  }

  measure: opportunities_new_business_partner_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_NEW_BUSINESS_PARTNER_SALES_QUALIFIED" ;;
  }

  measure: opportunities_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_SALES_QUALIFIED" ;;
    description: "Number of New Business opportunities that have been Sales Qualified by our sales team. New Business is based on the opportunity
    type in Salesforce   "
  }

  measure: opportunities_new_business_sdr_closed_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_NEW_BUSINESS_SDR_CLOSED_WON" ;;
    description: "Number of Closed Won New Business opportunities qualified by our SDR horseman lead sources "
  }

  measure: opportunities_new_business_sdr_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_NEW_BUSINESS_SDR_SALES_QUALIFIED" ;;
    description: "Number of New Business opportunities sales qualified by our SDR horseman lead sources "
  }

  measure: opportunities_expansion_closed_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_EXPANSION_CLOSED_WON" ;;
    description: "Number of Expansion opportunities that have been Closed Won. Expansion in this context means that the account has had a previous
    Closed Won opportunity for the same primary product   "
  }

  measure: opportunities_expansion_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_EXPANSION_SALES_QUALIFIED" ;;
    description: "Number of Expansion opportunities that have been Sales Qualified by our sales team. Expansion in this context means that the account
    has had a previous Closed Won opportunity for the same primary product   "
  }

  measure: opportunities_new_business_qualified_meeting_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.opportunities_new_business_qualified_meeting ;;
  }

  measure: expected_mrr_new_business_qualified_meeting_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.expected_mrr_new_business_qualified_meeting ;;
    description: "Number of Expansion opportunities that have been Sales Qualified by our sales team. Expansion in this context means that the account
    has had a previous Closed Won opportunity for the same primary product   "
  }


  measure: rev_contributing_organizations_non_additive {
    hidden: yes
    group_label: "Organizations"
    type: sum
    sql: ${TABLE}."REV_CONTRIBUTING_ORGANIZATIONS" ;;
    description: "Count of distinct organizations in a given month with at least one contract contributing revenue"
  }

  measure: saas_revenue_usd {
    group_label: "Revenue"
    label: "$ SaaS Revenue"
    type: sum
    sql: ${TABLE}."SAAS_REVENUE_USD" ;;
    description: "Total amount of SAAS revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where is_saas = TRUE."
    value_format_name: usd_0
  }

  measure: sdr_active {
    group_label: "Headcount"
    label: "# Active SDRs"
    type: sum
    sql: ${TABLE}."SDR_ACTIVE" ;;
    value_format_name: decimal_0
  }

  measure: sdr_ramped {
    group_label: "Headcount"
    label: "# Ramped SDRs"
    type: sum
    sql: ${TABLE}."SDR_RAMPED" ;;
    value_format_name: decimal_0
  }

  measure: paid_marketing_cost {
    group_label: "Marketing Costs"
    label: "$ Paid Marketing Cost"
    type: sum
    sql: ${TABLE}."PAID_MARKETING_COST" ;;
    description: "Funds spent on paid marketing (platform costs only)"
    value_format_name: usd_0
  }

  measure: paid_marketing_acquisition_cost {
    group_label: "Marketing Costs"
    label: "$ Paid Marketing Acquisition Cost"
    type: sum
    sql: ${TABLE}.paid_marketing_acquisition_cost ;;
    description: "Funds spent on paid marketing acquisition campaigns (platform costs only)"
    value_format_name: usd_0
  }

  measure: paid_marketing_awareness_cost {
    group_label: "Marketing Costs"
    label: "$ Paid Marketing Awareness Cost"
    type: sum
    sql: ${TABLE}.paid_marketing_awareness_cost ;;
    description: "Funds spent on paid marketing awareness campaigns (platform costs only)"
    value_format_name: usd_0
  }

  measure: paid_marketing_consideration_cost {
    group_label: "Marketing Costs"
    label: "$ Paid Marketing Consideration Cost"
    type: sum
    sql: ${TABLE}.paid_marketing_consideration_cost ;;
    description: "Funds spent on paid marketing consideration campaigns (platform costs only)"
    value_format_name: usd_0
  }

  measure: saas_revenue_usd_12m_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.saas_revenue_usd_12m ;;
    description: "SaaS revenue 12 months before the reporting month."
  }

  measure: saas_revenue_usd_0m_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.saas_revenue_usd_0m ;;
    description: "SaaS revenue at the reporting month, only for products which had revenue 12 months before the reporing month."
  }

  measure: revenue_usd_12m_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.revenue_usd_12m ;;
    description: "All revenue 12 months before the reporting month."
  }

  measure: revenue_usd_0m_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.revenue_usd_0m ;;
    description: "All revenue at the reporting month, only for products which had revenue 12 months before the reporing month."
  }

  measure: products_churning_end_of_month_orgs_above_500_usd {
    hidden: yes
    type: sum
    sql: ${TABLE}.products_churning_end_of_month_orgs_above_500_usd ;;
    description: "The number of products which are churning at the end of the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  measure: products_active_start_of_month_orgs_above_500_usd {
    hidden: yes
    type: sum
    sql: ${TABLE}.products_active_start_of_month_orgs_above_500_usd ;;
    description: "The number of products which are active at the start of the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  measure: products_churned_end_of_month_after_active_12m_orgs_above_500_usd {
    hidden: yes
    type: sum
    sql: ${TABLE}.products_churned_end_of_month_after_active_12m_orgs_above_500_usd ;;
    description: "The number of products lost in the last 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  measure: products_active_12m_orgs_above_500_usd {
    hidden: yes
    type: sum
    sql: ${TABLE}.products_active_12m_orgs_above_500_usd ;;
    description: "The number of products which were active 12 months before the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  measure: products_churned_in_next_12m_orgs_above_500_usd {
    hidden: yes
    type: sum
    sql: ${TABLE}.products_churned_in_next_12m_orgs_above_500_usd ;;
    description: "The number of products which are churning at the end of the reporting month and remain churned in the next 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  measure: products_won_back_in_next_12m_orgs_above_500_usd {
    hidden: yes
    type: sum
    sql: ${TABLE}.products_won_back_in_next_12m_orgs_above_500_usd ;;
    description: "The number of products which are churning at the end of the reporting month and are won back in the next 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

}
