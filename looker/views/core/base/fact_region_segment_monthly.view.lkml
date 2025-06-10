view: fact_region_segment_monthly {

  fields_hidden_by_default: yes
  sql_table_name:
   -- if dev -- dev_analytics.core.fact_region_segment_monthly
   -- if prod -- analytics.core.fact_region_segment_monthly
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

  measure: active_organizations {
    group_label: "Organizations"
    hidden: yes
    type: sum
    sql: ${TABLE}."ACTIVE_ORGANIZATIONS" ;;
  }

  measure: rev_contributing_organizations {
    group_label: "Organizations"
    hidden: yes
    type: sum
    sql: ${TABLE}."REV_CONTRIBUTING_ORGANIZATIONS" ;;
  }

  measure: payable_organizations {
    hidden: yes
    group_label: "Organizations"
    type: sum
    sql: ${TABLE}.payable_organizations ;;
  }

  measure: new_organizations {
    hidden: yes
    group_label: "Organizations"
    type: sum
    sql: ${TABLE}.new_organizations ;;
  }

  measure: cross_sell_organizations {
    hidden: yes
    group_label: "Organizations"
    type: sum
    sql: ${TABLE}.cross_sell_organizations ;;
  }

  measure: opportunities_new_logo_ae_won {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_NEW_LOGO_AE_WON" ;;
    description: "Number of New Business opportunities that have been Won. New Business is based on the opportunity type in Salesforce   "
  }

  measure: opportunities_new_logo_ae_sales_qualified {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_NEW_LOGO_AE_SALES_QUALIFIED" ;;
    description: "Number of New Business opportunities sales qualified by our Partner horseman lead sources "
  }

  measure: opportunities_won {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_WON" ;;
  }

  measure: opportunities_decided {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_DECIDED" ;;
  }

  measure: opportunities_cross_sell_won {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_CROSS_SELL_WON" ;;
  }

  measure: opportunities_cross_sell_sales_qualified {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_CROSS_SELL_SALES_QUALIFIED" ;;
    description: "Number of Cross-sell opportunities that have been Sales Qualified by our sales team. Cross-sell in this context refers to
    a new opportunity for an existing account that has not had a previous Won opportunity for the same primary product   "
  }

  measure: opportunities_new_logo_marketing_won {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_NEW_LOGO_MARKETING_WON" ;;
    description: "Number of Won New Business opportunities qualified by our Marketing horseman lead sources "
  }

  measure: opportunities_new_logo_marketing_sales_qualified {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_NEW_LOGO_MARKETING_SALES_QUALIFIED" ;;
    description: "Number of New Business opportunities sales qualified by our Marketing horseman lead sources "
  }

  measure: opportunities_new_logo_won {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_NEW_LOGO_WON" ;;
    description: "Number of New Business opportunities that have been Won. New Business is based on the opportunity type in Salesforce   "
  }

  measure: opportunities_new_logo_sales_qualified {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_NEW_LOGO_SALES_QUALIFIED" ;;
    description: "Number of New Business opportunities that have been Sales Qualified by our sales team. New Business is based on the opportunity
    type in Salesforce   "
  }

  measure: opportunities_new_logo_partner_won {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_NEW_LOGO_PARTNER_WON" ;;
    description: "Number of Won New Business opportunities qualified by our Partner horseman lead sources "
  }

  measure: opportunities_new_logo_partner_sales_qualified {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_NEW_LOGO_PARTNER_SALES_QUALIFIED" ;;
  }

  measure: opportunities_sales_qualified {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_SALES_QUALIFIED" ;;
    description: "Number of New Business opportunities that have been Sales Qualified by our sales team. New Business is based on the opportunity
    type in Salesforce   "
  }

  measure: opportunities_new_logo_sdr_won {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_NEW_LOGO_SDR_WON" ;;
    description: "Number of Won New Business opportunities qualified by our SDR horseman lead sources "
  }

  measure: opportunities_new_logo_sdr_sales_qualified {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_NEW_LOGO_SDR_SALES_QUALIFIED" ;;
    description: "Number of New Business opportunities sales qualified by our SDR horseman lead sources "
  }

  measure: opportunities_expansion_won {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_EXPANSION_WON" ;;
    description: "Number of Upsell opportunities that have been Won. Upsell in this context means that the account has had a previous
    Won opportunity for the same primary product   "
  }

  measure: opportunities_new_logo_decided {
    group_label: "Opportunities Decided"
    type: sum
    sql: ${TABLE}.opportunities_new_logo_decided ;;
    description: ""
  }

  measure: opportunities_expansion_sales_qualified {
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_EXPANSION_SALES_QUALIFIED" ;;
    description: "Number of Upsell opportunities that have been Sales Qualified by our sales team. Upsell in this context means that the account
    has had a previous Won opportunity for the same primary product   "
  }


  measure: opportunities_expansion_decided {
    type: sum
    sql: ${TABLE}.opportunities_expansion_decided ;;
    description: ""
  }

  measure: opportunities_cross_sell_decided {
    type: sum
    sql: ${TABLE}.opportunities_cross_sell_decided ;;
    description: ""
  }

  measure: opportunities_marketing_decided {
    type: sum
    sql: ${TABLE}.opportunities_marketing_decided ;;
    description: ""
  }

  measure: opportunities_new_logo_sales_qualified_target {
    type: sum
    sql: ${TABLE}.opportunities_new_logo_sales_qualified_target ;;
    description: ""
  }

  measure: opportunities_cross_sell_sales_qualified_target {
    type: sum
    sql: ${TABLE}.opportunities_cross_sell_sales_qualified_target ;;
    description: ""
  }

  measure: organizations_new_logo_target {
    type: sum
    sql: ${TABLE}.organizations_new_logo_target ;;
    description: ""
  }

  measure: organizations_cross_sell_target {
    type: sum
    sql: ${TABLE}.organizations_cross_sell_target ;;
    description: ""
  }

  measure: opportunities_ae_decided {
    type: sum
    sql: ${TABLE}.opportunities_ae_decided ;;
    description: ""
  }

  measure: opportunities_sdr_decided {
    type: sum
    sql: ${TABLE}.opportunities_sdr_decided ;;
    description: ""
  }

  measure: opportunities_partner_decided {
    type: sum
    sql: ${TABLE}.opportunities_partner_decided ;;
    description: ""
  }

  measure: website_sessions {
    type: sum
    sql: ${TABLE}.website_sessions ;;
  }

  measure: user_sessions {
    type: sum
    sql: ${TABLE}.user_sessions ;;
  }

  measure: mobile_app_sessions {
    type: sum
    sql: ${TABLE}.mobile_app_sessions ;;
  }

  measure: demo_booked_sessions {
    type: sum
    sql: ${TABLE}.demo_booked_sessions ;;
  }

  measure: resource_download_sessions {
    type: sum
    sql: ${TABLE}.resource_download_sessions ;;
  }

  measure: call_booked_sessions {
    type: sum
    sql: ${TABLE}.call_booked_sessions ;;
  }

  measure: saas_revenue_usd_12m {
    hidden: yes
    type: sum
    sql: ${TABLE}.saas_revenue_usd_12m ;;
    description: "SaaS revenue 12 months before the reporting month."
  }

  measure: saas_revenue_usd_0m {
    hidden: yes
    type: sum
    sql: ${TABLE}.saas_revenue_usd_0m ;;
    description: "SaaS revenue at the reporting month, only for organizations which had revenue 12 months before the reporing month."
  }

  measure: least_saas_revenue_usd_0m_12m {
    hidden: yes
    type: sum
    sql: ${TABLE}.least_saas_revenue_usd_0m_12m ;;
    description: "Least SaaS revenue between the reporting month and 12 months ago, only for organizations which had revenue 12 months before the reporing month."
  }

  measure: revenue_usd_12m {
    hidden: yes
    type: sum
    sql: ${TABLE}.revenue_usd_12m ;;
    description: "All revenue 12 months before the reporting month."
  }

  measure: revenue_usd_0m {
    hidden: yes
    type: sum
    sql: ${TABLE}.revenue_usd_0m ;;
    description: "All revenue at the reporting month, only for organizations which had revenue 12 months before the reporing month."
  }

  measure: least_revenue_usd_0m_12m {
    hidden: yes
    type: sum
    sql: ${TABLE}.least_revenue_usd_0m_12m ;;
    description: "Least all revenue between the reporting month and 12 months ago, only for organizations which had revenue 12 months before the reporing month."
  }

  measure: mrr_expanded_yoy {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_expanded_yoy ;;
    description: "Expanded MRR, reflecting the growth in SaaS revenue from existing customers over the past year."
  }

  measure: mrr_contracted_yoy {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_contracted_yoy ;;
    description: "Contracted MRR, indicating a decrease in SaaS revenue from active organizations/products over the past year."
  }

  measure: mrr_churned_yoy {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_churned_yoy ;;
    description: "SaaS revenue lost from organizations/products that churned by the end of this month, based on their revenue 12 months ago. Represents MRR churned year-over-year."
  }

  measure: mrr_cross_sell_yoy {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_cross_sell_yoy ;;
    description: "Added / Cross-Sell MRR, indicating an increase in SaaS revenue due to the addition of a new primary product from active organizations over the past year."
  }

  measure: mrr_new_mom {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_new_mom ;;
    description: "MRR gained from new business, reflecting revenue from new SaaS orgs compared to the previous month."
  }

  measure: mrr_expanded_mom {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_expanded_mom ;;
    description: "MRR expansion among existing customers compared to the previous month."
  }

  measure: mrr_contracted_mom {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_contracted_mom ;;
    description: "MRR reduction from current customers compared to the previous month."
  }

  measure: mrr_at_risk_mom {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_at_risk_mom ;;
    description: "MRR flagged as at risk, indicating revenue from orgs at risk compared to the previous month."
  }

  measure: mrr_returned_mom {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_returned_mom ;;
    description: "MRR returned, reflecting revenue from organizations that returned to active SaaS this month after previously being at risk."
  }

  measure: mrr_won_back_mom {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_won_back_mom ;;
    description: "MRR regained from won-back organizations, compared to the previous month."
  }

  measure: mrr_churned_mom {
    type: sum
    hidden: yes
    sql: ${TABLE}.mrr_churned_mom ;;
    description: "Added / Cross-Sell MRR, indicating an increase in SaaS revenue due to the addition of a new primary product from active organizations over the past year."
  }

  measure: orgs_churning_end_of_month_orgs_above_500_usd {
    hidden: yes
    type: sum
    sql: ${TABLE}.orgs_churning_end_of_month_orgs_above_500_usd ;;
    description: "The number of organizations which are churning at the end of the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  measure: orgs_active_start_of_month_orgs_above_500_usd {
    hidden: yes
    type: sum
    sql: ${TABLE}.orgs_active_start_of_month_orgs_above_500_usd ;;
    description: "The number of organizations which are active at the start of the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  measure: orgs_churned_end_of_month_after_active_12m_orgs_above_500_usd {
    hidden: yes
    type: sum
    sql: ${TABLE}.orgs_churned_end_of_month_after_active_12m_orgs_above_500_usd ;;
    description: "The number of organizations lost in the last 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  measure: orgs_active_12m_orgs_above_500_usd {
    hidden: yes
    type: sum
    sql: ${TABLE}.orgs_active_12m_orgs_above_500_usd ;;
    description: "The number of organizations which were active 12 months before the reporting month. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  measure: orgs_churned_in_next_12m_orgs_above_500_usd {
    hidden: yes
    type: sum
    sql: ${TABLE}.orgs_churned_in_next_12m_orgs_above_500_usd ;;
    description: "The number of organizations which are churning at the end of the reporting month and remain churned in the next 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  measure: orgs_won_back_in_next_12m_orgs_above_500_usd {
    hidden: yes
    type: sum
    sql: ${TABLE}.orgs_won_back_in_next_12m_orgs_above_500_usd ;;
    description: "The number of organizations which are churning at the end of the reporting month and are won back in the next 12 months. Only for organizations which have spent $500 at least once (thus excluding self-service and small IC customers)."
  }

  measure: orgs_churning_end_of_month {
    hidden: yes
    type: sum
    sql: ${TABLE}.orgs_churning_end_of_month ;;
    description: "The number of organizations which are churning at the end of the reporting month."
  }

  measure: orgs_active_start_of_month {
    hidden: yes
    type: sum
    sql: ${TABLE}.orgs_active_start_of_month ;;
    description: "The number of organizations which are active at the start of the reporting month."
  }

  measure: orgs_churned_end_of_month_after_active_12m{
    hidden: yes
    type: sum
    sql: ${TABLE}.orgs_churned_end_of_month_after_active_12m ;;
    description: "The number of organizations lost in the last 12 months."
  }

  measure: orgs_active_12m {
    hidden: yes
    type: sum
    sql: ${TABLE}.orgs_active_12m ;;
    description: "The number of organizations which were active 12 months before the reporting month."
  }

  measure: orgs_churned_in_next_12m {
    hidden: yes
    type: sum
    sql: ${TABLE}.orgs_churned_in_next_12m ;;
    description: "The number of organizations which are churning at the end of the reporting month and remain churned in the next 12 months."
  }

  measure: orgs_won_back_in_next_12m {
    hidden: yes
    type: sum
    sql: ${TABLE}.orgs_won_back_in_next_12m_orgs_above_500_usd ;;
    description: "The number of organizations which are churning at the end of the reporting month and are won back in the next 12 months."
  }

  measure: new_commit_acv {
    type: sum
    hidden: yes
    sql: ${TABLE}.new_commit_acv ;;
    description: "Order Form's Total Committed Recurring Revenue divided by the Order Form's duration (in years), attributed to the Order Form's Won Month. Includes all types of Order Forms that are not Renewals, which are New Business, Expansion, Supersede, Co-term."
  }

  measure: renewal_acv {
    type: sum
    hidden: yes
    sql: ${TABLE}.renewal_acv ;;
    description: "Order Form's Total Committed Recurring Revenue divided by the Order Form's duration (in years), attributed to the Order Form's Won Month. Only includes Auto-Renewals and Sales Led Renewals."
  }
}
