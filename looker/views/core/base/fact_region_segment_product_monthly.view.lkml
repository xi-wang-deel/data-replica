view: fact_region_segment_product_monthly {
  sql_table_name:
   -- if dev -- dev_analytics.core.fact_region_segment_product_monthly
   -- if prod -- analytics.core.fact_region_segment_product_monthly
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
    description: "We map metrics onto month by time of occurence. For example: SQOs are mapped in the month where the opportunity was qualified"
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
    description: "The primary product to which the metrics maps (options: EOR, IC, COR, GP, USP, DHR, ENG, PEO, MOB).
Details here: https://docs.google.com/document/d/1nqUmA7dPXSB-UMU5s0KlD7lZ2RupV-xpdL8Efoc1Rzg/edit"

  }

  dimension: region {
    type: string
    sql: ${TABLE}."REGION" ;;
    description: "If the metric can be attributed to an organization, we use the Account Owner Region. Region/SubRegion structure and attribution are owned by the RevOps team, here: https://docs.google.com/spreadsheets/d/1Lq5yDmQTCqiH8x3LB9qwHVT5RwhGtB1wYjpcKEe-WnM/edit#gid=1234915232"
  }

  dimension: segment {
    type: string
    sql: ${TABLE}."SEGMENT" ;;
    description: "If the metric can be attributed to an organization, we use the Account Owner Segment. If the owner owns multipe segments, we use the Account Segment data from Salesforce. (Options: SMB, MM, ENT)"
  }

  dimension: sub_region {
    type: string
    sql: ${TABLE}."SUB_REGION" ;;
    description: "If the metric can be attributed to an organization, we use the Account Owner SubRegion. Region/SubRegion structure and attribution are owned by the RevOps team, here: https://docs.google.com/spreadsheets/d/1Lq5yDmQTCqiH8x3LB9qwHVT5RwhGtB1wYjpcKEe-WnM/edit#gid=1234915232"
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
    description: "The overarching Business Unit to which the metric is atttributed. There are different ways in which this mapping occurs, e.g. for Revenue, we link revenue streams, for opportunities it's based on the product codes in the quote. "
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

  measure: new_organizations_non_additive {
    hidden: yes
    group_label: "Organizations"
    type: sum
    sql: ${TABLE}.new_organizations ;;
  }

  measure: cross_sell_organizations_non_additive {
    hidden: yes
    group_label: "Organizations"
    type: sum
    sql: ${TABLE}.cross_sell_organizations ;;
  }

  measure: ae_active {
    group_label: "Headcount"
    label: "# Active AEs"
    type: sum
    sql: ${TABLE}."AE_ACTIVE" ;;
    value_format_name: decimal_0
    description: "Unique Account Executives with at least 1 activity in Salesforce in the observed timeframe. "
  }

  measure: ae_ramped {
    group_label: "Headcount"
    label: "# Ramped AEs"
    type: sum
    sql: ${TABLE}."AE_RAMPED" ;;
    value_format_name: decimal_0
    description: "Is the % sum of all ramped Account Executives that have at least 1 activity in Salesforce. E.g. if we have one rep at 50% and one rep fully ramped, we have 1.5 ramped reps. Note: if a Rep's first activity is in before the 15th of their first month, we count that month towards ramp, if it's in the last 15 days, we start the ramp the next month. We apply a slightly simplified Ramp Schedule (here). The official OpenDeel, which is slightly more complex here. "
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
    description: "Number of contracts that ended (is_contract_ended = true) for an organization in given time period."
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
    description: "Unique Global Workforce Consultants (GWCs) with at least 1 activity in Salesforce in the observed timeframe. GWCs focus on selling to existing customers."
  }

  measure: gwc_ramped {
    group_label: "Headcount"
    label: "# Ramped GWCs"
    type: sum
    sql: ${TABLE}."GWC_RAMPED" ;;
    value_format_name: decimal_0
    description: "Is the % sum of all ramped Global Workforce Consultants (GWCs) that have at least 1 activity in Salesforce. E.g. if we have one rep at 50% and one rep fully ramped, we have 1.5 ramped reps. Note: if a Rep's first activity is in before the 15th of their first month, we count that month towards ramp, if it's in the last 15 days, we start the ramp the next month. GWCs focus on selling to existing customers. We apply a slightly simplified Ramp Schedule (here). The official OpenDeel, which is slightly more complex here. "
  }

  measure: expected_mrr_won {
    group_label: "Opportunities - MRR"
    label: "$ eMRR Won"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_WON" ;;
    description: "Total Expected MRR of products within the observed dimensions that have been Won in the observed time-window. Expected MRR is calculated as the highest recurring revenue that will be generated in the first year of a opportunity. "
    value_format_name: usd_0
  }

  measure: expected_mrr_cross_sell_won {
    group_label: "Opportunities - MRR"
    label: "$ x-Sell eMRR Won"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_CROSS_SELL_WON" ;;
    description: "Expected MRR for Cross-sell opportunities that have been Won by our sales team. Cross-sell in this context refers to
    a new opportunity for an existing account that has not had a previous Won opportunity for the same primary product   "
    value_format_name: usd_0
  }

  measure: expected_mrr_cross_sell_sales_qualified {
    group_label: "Opportunities - MRR"
    label: "$ x-Sell eMRR Sales Qualified"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_CROSS_SELL_SALES_QUALIFIED" ;;
    description: "MRR for Cross-sell opportunities that have been Sales Qualified by our sales team. Cross-sell in this context refers to
    a new opportunity for an existing account that has not had a previous Won opportunity for the same primary product   "
    value_format_name: usd_0
  }

  measure: expected_mrr_new_logo_won {
    group_label: "Opportunities - MRR"
    label: "$ New Logo eMRR Won"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_NEW_LOGO_WON" ;;
    description: "Expected MRR for New Business opportunities that have been Won by our sales team. New Business is based on the opportunity type in Salesforce. Note: there are some cases where new accounts can have multipe New Business Opportunities (e.g. when a AE sells multiple products in the crediting window of a new customers)."
    value_format_name: usd_0
  }

  measure: expected_mrr_new_logo_sales_qualified {
    group_label: "Opportunities - MRR"
    label: "$ NewLogo eMRR Sales Qualified"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_NEW_LOGO_SALES_QUALIFIED" ;;
    description: "Expected MRR for New Business opportunities that have been Sales Qualified by our sales team. New Business is based on the opportunity
    type in Salesforce   "
    value_format_name: usd_0
  }

  measure: expected_mrr_sales_qualified {
    group_label: "Opportunities - MRR"
    label: "$ eMRR Sales Qualfied"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_SALES_QUALIFIED" ;;
    description: "Expected MRR for opportunities that have been Sales Qualified in the observed timeframe"
    value_format_name: usd_0
  }

  measure: expected_mrr_new_logo_marketing_sales_qualified {
    group_label: "Opportunities - Horsemen"
    label: "$ eMRR Sales Qualfied - Marketing"
    type: sum
    sql: ${TABLE}.expected_mrr_new_logo_marketing_sales_qualified ;;
    description: "Expected MRR of Opportunities that were Sales Qualified by Marketing Lead Sources in the observed timeframe"
    value_format_name: usd_0
  }

  measure: expected_mrr_new_logo_ae_sales_qualified {
    group_label: "Opportunities - Horsemen"
    label: "$ eMRR Sales Qualfied - AE"
    type: sum
    sql: ${TABLE}.expected_mrr_new_logo_ae_sales_qualified ;;
    description: "Expected MRR of Opportunities that were Sales Qualified by Outbound-AEs in the observed timeframe"
    value_format_name: usd_0
  }

  measure: expected_mrr_new_logo_sdr_sales_qualified {
    group_label: "Opportunities - Horsemen"
    label: "$ eMRR Sales Qualfied - SDR"
    type: sum
    sql: ${TABLE}.expected_mrr_new_logo_sdr_sales_qualified ;;
    description: ""
    value_format_name: usd_0
  }

  measure: expected_mrr_new_logo_partner_sales_qualified {
    group_label: "Opportunities - Horsemen"
    label: "$ eMRR Sales Qualfied - Partner"
    type: sum
    sql: ${TABLE}.expected_mrr_new_logo_partner_sales_qualified ;;
    description: "Expected MRR of Opportunities that were Sales Qualified by Partner Lead Sources in the observed timeframe"
    value_format_name: usd_0
  }

  measure: expected_mrr_expansion_won {
    group_label: "Opportunities - MRR"
    label: "$ Expansion eMRR Won"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_EXPANSION_WON" ;;
    description: "Expected MRR for expansion opportunities that have been Won by our sales team. expansion in this context means that the account has had a previous Closed Won opportunity for the same primary product"
    value_format_name: usd_0
  }

  measure: expected_mrr_expansion_sales_qualified {
    group_label: "Opportunities - MRR"
    label: "$ Expansion eMRR Sales Qualified"
    type: sum
    sql: ${TABLE}."EXPECTED_MRR_EXPANSION_SALES_QUALIFIED" ;;
    description: "Expected MRR for expansion opportunities that have been Sales Qualified by our sales team. expansion in this context means that the account has had a previous Won opportunity for the same primary product"
    value_format_name: usd_0
  }

  measure: opportunities_new_logo_ae_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_NEW_LOGO_AE_WON" ;;
    description: "Number of New Business opportunities that have been Won. New Business is based on the opportunity type in Salesforce   "
  }

  measure: opportunities_new_logo_ae_sales_qualified_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_NEW_LOGO_AE_SALES_QUALIFIED" ;;
  }

  measure: opportunities_won_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_WON" ;;
  }

  measure: opportunities_decided_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.opportunities_decided ;;
  }

  measure: opportunities_new_logo_decided_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.opportunities_new_logo_decided ;;
  }

  measure: opportunities_expansion_decided_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.opportunities_expansion_decided ;;
  }

  measure: opportunities_cross_sell_decided_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.opportunities_cross_sell_decided ;;
  }

  measure: opportunities_cross_sell_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_CROSS_SELL_WON" ;;
  }

  measure: opportunities_cross_sell_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_CROSS_SELL_SALES_QUALIFIED" ;;
    description: "Number of Cross-sell opportunities that have been Sales Qualified by our sales team. Cross-sell in this context refers to
    a new opportunity for an existing account that has not had a previous Won opportunity for the same primary product   "
  }

  measure: opportunities_new_logo_marketing_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_NEW_LOGO_MARKETING_WON" ;;
    description: "Number of Won New Business opportunities qualified by our Marketing horseman lead sources "
  }

  measure: opportunities_new_logo_marketing_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_NEW_LOGO_MARKETING_SALES_QUALIFIED" ;;
    description: "Number of New Business opportunities sales qualified by our Marketing horseman lead sources "
  }

  measure: opportunities_new_logo_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_NEW_LOGO_WON" ;;
    description: "Number of New Business opportunities that have been Won. New Business is based on the opportunity type in Salesforce   "
  }

  measure: opportunities_new_logo_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_NEW_LOGO_SALES_QUALIFIED" ;;
    description: "Number of New Business opportunities that have been Sales Qualified by our sales team. New Business is based on the opportunity
    type in Salesforce   "
  }

  measure: opportunities_new_logo_partner_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_NEW_LOGO_PARTNER_WON" ;;
    description: "Number of Won New Business opportunities qualified by our Partner horseman lead sources "
  }

  measure: opportunities_new_logo_partner_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_NEW_LOGO_PARTNER_SALES_QUALIFIED" ;;
  }

  measure: opportunities_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_SALES_QUALIFIED" ;;
    description: "Number of New Business opportunities that have been Sales Qualified by our sales team. New Business is based on the opportunity
    type in Salesforce   "
  }

  measure: opportunities_new_logo_sdr_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_NEW_LOGO_SDR_WON" ;;
    description: "Number of Won New Business opportunities qualified by our SDR horseman lead sources "
  }

  measure: opportunities_new_logo_sdr_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_NEW_LOGO_SDR_SALES_QUALIFIED" ;;
    description: "Number of New Business opportunities sales qualified by our SDR horseman lead sources "
  }

  measure: opportunities_expansion_won_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_EXPANSION_WON" ;;
    description: "Number of Expansion opportunities that have been Won. Expansion in this context means that the account has had a previous
    Won opportunity for the same primary product   "
  }

  measure: opportunities_expansion_sales_qualified_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}."OPPORTUNITIES_EXPANSION_SALES_QUALIFIED" ;;
    description: "Number of Expansion opportunities that have been Sales Qualified by our sales team. Expansion in this context means that the account
    has had a previous Won opportunity for the same primary product   "
  }

  measure: rev_contributing_organizations_non_additive {
    hidden: yes
    group_label: "Organizations"
    type: sum
    sql: ${TABLE}."REV_CONTRIBUTING_ORGANIZATIONS" ;;
    description: "Count of distinct organizations in a given month with at least one contract contributing revenue"
  }

  measure: opportunities_new_business_sales_qualified_target_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.opportunities_new_business_sales_qualified_target ;;
  }

  measure: website_sessions_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.website_sessions ;;
  }

  measure: user_sessions_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.user_sessions ;;
  }

  measure: mobile_app_sessions_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.mobile_app_sessions ;;
  }

  measure: demo_booked_sessions_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.demo_booked_sessions ;;
  }

  measure: call_booked_sessions_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.call_booked_sessions ;;
  }

  measure: resource_download_sessions_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.resource_download_sessions ;;
  }

  measure: opportunities_new_logo_sales_qualified_target_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.opportunities_new_logo_sales_qualified_target ;;
  }

  measure: opportunities_cross_sell_sales_qualified_target_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.opportunities_cross_sell_sales_qualified_target ;;
  }

  measure: organizations_new_logo_target_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.organizations_new_logo_target ;;
  }

  measure: organizations_cross_sell_target_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.organizations_cross_sell_target ;;
  }

  measure: saas_revenue_target {
    group_label: "Targets"
    label: "$ SaaS Revenue Target"
    type: sum
    sql: ${TABLE}.saas_revenue_target ;;
    description: "Target for $ SaaS Revenue"
    value_format_name: usd_0
  }

  measure: expected_mrr_new_logo_target {
    group_label: "Targets"
    label: "$ eMRR Target - New Logo"
    type: sum
    sql: ${TABLE}.expected_mrr_new_logo_target ;;
    description: "Target for total $ expected MRR for all sales qualified new logo opportunities"
    value_format_name: usd_0
  }

  measure: expected_mrr_cross_sell_target {
    group_label: "Targets"
    label: "$ eMRR Target - Cross-Sell"
    type: sum
    sql: ${TABLE}.expected_mrr_cross_sell_target ;;
    description: "Target for total $ expected MRR for all sales qualified cross-sell opportunities"
    value_format_name: usd_0
  }

  measure: revenue_new_logo_target {
    group_label: "Targets"
    label: "$ Revenue Target - New Logo"
    type: sum
    sql: ${TABLE}.revenue_new_logo_target ;;
    description: "$ target for new logo revenue"
    value_format_name: usd_0
  }

  measure: revenue_cross_sell_target {
    group_label: "Targets"
    label: "$ Revenue Target - Cross-Sell"
    type: sum
    sql: ${TABLE}.revenue_cross_sell_target ;;
    description: "$ target for cross-sell revenue"
    value_format_name: usd_0
  }

  measure: revenue_existing_business_target {
    group_label: "Targets"
    label: "$ Revenue Target - Existing Business"
    type: sum
    sql: ${TABLE}.revenue_existing_business_target ;;
    description: "$ target for existing business revenue"
    value_format_name: usd_0
  }

  measure: revenue_total_target {
    group_label: "Targets"
    label: "$ Revenue Target - Total"
    type: number
    sql: ${revenue_new_logo_target} + ${revenue_existing_business_target} + ${revenue_cross_sell_target} ;;
    description: "sum of $ targets for new + cross-sell + existing business revenue"
    value_format_name: usd_0
  }

  measure: ae_ramped_target {
    group_label: "Targets"
    label: "# AE Ramped Target"
    type: sum
    sql: ${TABLE}.ae_ramped_target ;;
    description: "Target for number of ramped AEs"
    value_format_name: decimal_0
  }

  measure: gwc_ramped_target {
    group_label: "Targets"
    label: "# GWC Ramped Target"
    type: sum
    sql: ${TABLE}.gwc_ramped_target ;;
    description: "Target for number of ramped outbound SDRs"
    value_format_name: decimal_0
  }

  measure: outbound_sdr_ramped_target {
    group_label: "Targets"
    label: "# Outbound SDR Ramped Target"
    type: sum
    sql: ${TABLE}.outbound_sdr_ramped_target ;;
    description: "Target for number of ramped outbound SDRs"
    value_format_name: decimal_0
  }

  measure: saas_revenue_usd {
    hidden: yes
    group_label: "Revenue"
    label: "$ SaaS Revenue"
    type: sum
    sql: ${TABLE}."SAAS_REVENUE_USD" ;;
    description: "Total amount of SAAS revenue we receive from our customer, measured in USD. This includes revenue from revenue streams where is_saas = TRUE."
    value_format_name: usd_0
  }

  measure: saas_revenue_deel_governed_usd {
    group_label: "Revenue"
    label: "$ SaaS Revenue - Deel Governed"
    type: sum
    sql: ${TABLE}."SAAS_REVENUE_DEEL_GOVERNED_USD" ;;
    description: "Total amount of SaaS revenue for Deel governed revenue streams in USD (e.g. excluding PYSP, PYG). This includes revenue from revenue streams where revenue_type = 'SaaS Subscription'."
    value_format_name: usd_0
  }

  measure: revenue_usd {
    group_label: "Revenue"
    label: "$ Revenue"
    type: sum
    sql: ${TABLE}."REVENUE_USD" ;;
    description: "Total amount of revenue (SAAS + services) we receive from our customer, measured in USD."
    value_format_name: usd_0
  }

  measure: new_logo_revenue_usd {
    hidden: yes
    group_label: "Revenue"
    label: "$ New Logo Revenue"
    type: sum
    sql: ${TABLE}."NEW_LOGO_REVENUE_USD" ;;
    description: "All Revenue when Organization Lifecycle Status is New Logo. New Logo is in the first month where a customer generates SaaS revenue for the first time or after 6 months of no SaaS revenue."
    value_format_name: usd_0
  }

  measure: cross_sell_revenue_usd {
    hidden: yes
    group_label: "Revenue"
    label: "$ Cross-Sell Revenue"
    type: sum
    sql: ${TABLE}."CROSS_SELL_REVENUE_USD" ;;
    description: "All Revenue when Organization Lifecycle Status is Cross-Sell. Cross-Sell is in the first month where an existing customer has generated SaaS revenue in the last 6 months, but not for this primary product."
    value_format_name: usd_0
  }

  measure: existing_business_revenue_usd {
    hidden: yes
    group_label: "Revenue"
    label: "$ Existing Business Revenue"
    type: sum
    sql: ${TABLE}."EXISTING_BUSINESS_REVENUE_USD" ;;
    description: "All Revenue when Organization Lifecycle Status is Existing Business. Existing Business is all revenue not considered New Logo or Cross-Sell, meaning the primary product had SaaS Revenue within the last 6 months."
    value_format_name: usd_0
  }

  measure: existing_business_revenue_usd_mom {
    hidden: yes
    group_label: "Revenue"
    label: "$ Change Existing Business Revenue - Month-over-Month"
    type: sum
    sql: ${TABLE}."EXISTING_BUSINESS_REVENUE_USD_MOM" ;;
    description: "Month-over-Month change in Existing Business Revenue USD."
    value_format_name: usd_0
  }

  measure: new_logo_saas_revenue_usd {
    group_label: "Revenue"
    label: "$ New Logo SaaS Revenue"
    type: sum
    sql: ${TABLE}."NEW_LOGO_SAAS_REVENUE_USD" ;;
    description: "SaaS Revenue when Organization Lifecycle Status is New Logo. New Logo is in the first month where a customer generates SaaS revenue for the first time or after 6 months of no SaaS revenue."
    value_format_name: usd_0
  }

  measure: cross_sell_saas_revenue_usd {
    group_label: "Revenue"
    label: "$ Cross-Sell SaaS Revenue"
    type: sum
    sql: ${TABLE}."CROSS_SELL_SAAS_REVENUE_USD" ;;
    description: "SaaS Revenue when Organization Lifecycle Status is Cross-Sell. Cross-Sell is in the first month where an existing customer has generated SaaS revenue in the last 6 months, but not for this primary product."
    value_format_name: usd_0
  }

  measure: existing_business_saas_revenue_usd {
    group_label: "Revenue"
    label: "$ Existing Business SaaS Revenue"
    type: sum
    sql: ${TABLE}."EXISTING_BUSINESS_SAAS_REVENUE_USD" ;;
    description: "SaaS Revenue when Organization Lifecycle Status is Existing Business. Existing Business is all revenue not considered New Logo or Cross-Sell, meaning the primary product had SaaS Revenue within the last 6 months."
    value_format_name: usd_0
  }

  measure: existing_business_saas_revenue_usd_mom {
    group_label: "Revenue"
    label: "$ Change Existing Business SaaS Revenue - Month-over-Month"
    type: sum
    sql: ${TABLE}."EXISTING_BUSINESS_SAAS_REVENUE_USD_MOM" ;;
    description: "Month-over-Month change in Existing Business SaaS Revenue USD."
    value_format_name: usd_0
  }

  measure: sdr_active {
    group_label: "Headcount"
    label: "# Active SDRs"
    type: sum
    sql: ${TABLE}."SDR_ACTIVE" ;;
    value_format_name: decimal_0
    description: "Unique SDR with at least 1 activity in Salesforce in the observed timeframe. SDR focus on sourcing opportunities for new and existing customers."
  }

  measure: sdr_ramped {
    group_label: "Headcount"
    label: "# Ramped SDRs"
    type: sum
    sql: ${TABLE}."SDR_RAMPED" ;;
    value_format_name: decimal_0
    description: "Is the % sum of all ramped SDRs that have at least 1 activity in Salesforce. E.g. if we have one rep at 50% and one rep fully ramped, we have 1.5 ramped reps. Note: if a Rep's first activity is in before the 15th of their first month, we count that month towards ramp, if it's in the last 15 days, we start the ramp the next month. We apply a slightly simplified Ramp Schedule (here). The official OpenDeel, which is slightly more complex here.  "
  }

  measure: paid_marketing_cost {
    group_label: "Marketing Costs"
    label: "$ Paid Marketing Cost"
    type: sum
    sql: ${TABLE}."PAID_MARKETING_COST" ;;
    description: "Total funds spent on paid marketing in the observed timeframe"
    value_format_name: usd_0
  }

  measure: paid_marketing_acquisition_cost {
    group_label: "Marketing Costs"
    label: "$ Paid Marketing Acquisition Cost"
    type: sum
    sql: ${TABLE}.paid_marketing_acquisition_cost ;;
    description: "Funds spent on paid marketing acquisition campaigns in the observed timeframe"
    value_format_name: usd_0
  }

  measure: paid_marketing_awareness_cost {
    group_label: "Marketing Costs"
    label: "$ Paid Marketing Awareness Cost"
    type: sum
    sql: ${TABLE}.paid_marketing_awareness_cost ;;
    description: "Funds spent on paid marketing awareness campaigns in the observed timeframe"
    value_format_name: usd_0
  }

  measure: paid_marketing_consideration_cost {
    group_label: "Marketing Costs"
    label: "$ Paid Marketing Consideration Cost"
    type: sum
    sql: ${TABLE}.paid_marketing_consideration_cost ;;
    description: "Funds spent on paid marketing consideration campaigns in the observed timeframe"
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

  measure: least_saas_revenue_usd_0m_12m_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.least_saas_revenue_usd_0m_12m ;;
    description: "Least SaaS revenue between the reporting month and 12 months ago, only for products which had revenue 12 months before the reporing month."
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

  measure: least_revenue_usd_0m_12m_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.least_revenue_usd_0m_12m ;;
    description: "Least all revenue between the reporting month and 12 months ago, only for products which had revenue 12 months before the reporing month."
  }

  measure: mrr_expanded_yoy_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_expanded_yoy ;;
    description: "Expanded MRR, reflecting the growth in SaaS revenue from existing customers over the past year."
  }

  measure: mrr_contracted_yoy_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_contracted_yoy ;;
    description: "Contracted MRR, indicating a decrease in SaaS revenue from active organizations/products over the past year."
  }

  measure: mrr_churned_yoy_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_churned_yoy ;;
    description: "SaaS revenue lost from organizations/products that churned by the end of this month, based on their revenue 12 months ago. Represents MRR churned year-over-year."
  }

  measure: mrr_new_mom_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_new_mom ;;
    description: "MRR gained from new business, reflecting revenue from new SaaS products compared to the previous month."
  }

  measure: mrr_expanded_mom_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_expanded_mom ;;
    description: "MRR expansion among existing customers compared to the previous month."
  }

  measure: mrr_contracted_mom_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_contracted_mom ;;
    description: "MRR reduction from current customers compared to the previous month."
  }

  measure: mrr_at_risk_mom_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_at_risk_mom ;;
    description: "MRR flagged as at risk, indicating revenue from products at risk compared to the previous month."
  }

  measure: mrr_returned_mom_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_returned_mom ;;
    description: "MRR returned, reflecting revenue from products that returned to active SaaS this month after previously being at risk."
  }

  measure: mrr_won_back_mom_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_won_back_mom ;;
    description: "MRR regained from won-back products, compared to the previous month."
  }

  measure: mrr_churned_mom_non_additive {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_churned_mom ;;
    description: "Added / Cross-Sell MRR, indicating an increase in SaaS revenue due to the addition of a new primary product from active organizations over the past year."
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

  measure: products_churning_end_of_month {
    hidden: yes
    type: sum
    sql: ${TABLE}.products_churning_end_of_month ;;
    description: "The number of products which are churning at the end of the reporting month."
  }

  measure: products_active_start_of_month {
    hidden: yes
    type: sum
    sql: ${TABLE}.products_active_start_of_month ;;
    description: "The number of products which are active at the start of the reporting month. "
  }

  measure: products_churned_end_of_month_after_active_12m {
    hidden: yes
    type: sum
    sql: ${TABLE}.products_churned_end_of_month_after_active_12m ;;
    description: "The number of products lost in the last 12 months."
  }

  measure: products_active_12m {
    hidden: yes
    type: sum
    sql: ${TABLE}.products_active_12m ;;
    description: "The number of products which were active 12 months before the reporting month."
  }

  measure: products_churned_in_next_12m {
    hidden: yes
    type: sum
    sql: ${TABLE}.products_churned_in_next_12m ;;
    description: "The number of products which are churning at the end of the reporting month and remain churned in the next 12 months."
  }

  measure: products_won_back_in_next_12m {
    hidden: yes
    type: sum
    sql: ${TABLE}.products_won_back_in_next_12m ;;
    description: "The number of products which are churning at the end of the reporting month and are won back in the next 12 months."
  }

  measure: committed_revenue_usd {
    group_label: "Order Forms"
    label: "$ Committed Revenue"
    type: sum
    sql: ${TABLE}.committed_revenue_usd ;;
    description: "Total committed revenue in the month, including both recurring and one-time commitments."
    drill_fields: [detail*, committed_revenue_usd]
    value_format_name: currency_value_format
  }

  measure: committed_recurring_revenue_usd {
    group_label: "Order Forms"
    label: "$ Committed Recurring Revenue"
    type: sum
    sql: ${TABLE}.committed_recurring_revenue_usd ;;
    description: "Total committed revenue in the month, if the product is recurring."
    drill_fields: [detail*, committed_recurring_revenue_usd]
    value_format_name: currency_value_format
  }

  measure: net_realized_recurring_commitment_usd {
    group_label: "Order Forms"
    label: "$ Net Realized Recurring Commitment"
    type: sum
    sql: ${TABLE}.net_realized_recurring_commitment_usd ;;
    description: "For Primary Products that have Committed Recurring Revenue, it is the Recurring Revenue recognized."
    drill_fields: [detail*, net_realized_recurring_commitment_usd]
    value_format_name: currency_value_format
  }

  measure: gross_realized_recurring_commitment_usd {
    group_label: "Order Forms"
    label: "$ Gross Realized Recurring Commitment"
    type: sum
    sql: ${TABLE}.gross_realized_recurring_commitment_usd ;;
    description: "For Primary Products that have Committed Recurring Revenue, it is the Recurring Revenue recognized but capped at Committed Recurring Revenue."
    drill_fields: [detail*, gross_realized_recurring_commitment_usd]
    value_format_name: currency_value_format
  }

  measure: new_commit_tcv {
    group_label: "Order Forms"
    label: "$ New Commit TCV"
    type: sum
    sql: ${TABLE}.new_commit_tcv ;;
    description: "Total Committed Revenue of the Order Form, attributed to the Order Form's Won Month. Includes all types of Order Forms that are not Renewals, which are New Business, Expansion, Supersede, Co-term."
    drill_fields: [detail*, new_commit_tcv]
    value_format_name: currency_value_format
  }

  measure: new_commit_annual_run_rate_usd {
    group_label: "Order Forms"
    label: "$ New Commit Run Rate"
    type: sum
    sql: ${TABLE}.new_commit_annual_run_rate_usd ;;
    description: "Annualized Committed Recurring Revenue based on line items active in the last month of the order form, or annual line items in the last year of the order form. Attributed to the Order Form's Won Month. Includes all types of Order Forms that are not Renewals, which are New Business, Expansion, Supersede, Co-term."
    drill_fields: [detail*, new_commit_annual_run_rate_usd]
    value_format_name: currency_value_format
  }

  measure: new_commit_acv_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.new_commit_acv ;;
    description: "Order Form's Total Committed Recurring Revenue divided by the Primary Product's duration (in years), attributed to the Order Form's Won Month. Includes all types of Order Forms that are not Renewals, which are New Business, Expansion, Supersede, Co-term."
    value_format_name: currency_value_format
  }

  measure: renewal_tcv {
    group_label: "Order Forms"
    label: "$ Renewal TCV"
    type: sum
    sql: ${TABLE}.renewal_tcv ;;
    description: "Total Committed Revenue of the Order Form, attributed to the Order Form's Won Month. Only includes Auto-Renewals and Sales Led Renewals."
    drill_fields: [detail*, renewal_tcv]
    value_format_name: currency_value_format
  }

  measure: renewal_annual_run_rate_usd {
    group_label: "Order Forms"
    label: "$ Renewal Run Rate"
    type: sum
    sql: ${TABLE}.renewal_annual_run_rate_usd ;;
    description: "Annualized Committed Recurring Revenue based on line items active in the last month of the order form, or annual line items in the last year of the order form. Attributed to the Order Form's Won Month. Only includes Auto-Renewals and Sales Led Renewals."
    drill_fields: [detail*, renewal_annual_run_rate_usd]
    value_format_name: currency_value_format
  }

  measure: renewal_acv_non_additive {
    hidden: yes
    type: sum
    sql: ${TABLE}.renewal_acv ;;
    description: "Order Form's Total Committed Recurring Revenue divided by the Primary Product's duration (in years), attributed to the Order Form's Won Month. Only includes Auto-Renewals and Sales Led Renewals."
    value_format_name: currency_value_format
  }

}
