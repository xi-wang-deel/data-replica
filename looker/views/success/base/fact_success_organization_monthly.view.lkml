view: fact_success_organization_monthly {
  sql_table_name:
   -- if dev -- dev_analytics.customer_success.fact_success_organization_monthly
   -- if prod -- analytics.customer_success.fact_success_organization_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'GONCALO_REBELO' ;;
## Created date:02/18/25;;
## Updated date:02/18/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "This is a unique md5 hash on month and organization id."
  }

  dimension: organization_id {
    group_label: "Organization Dimensions"
    label: "Organization ID"
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Deel organization identifier that the revenue activity is attributed to"
  }

  dimension: account_id {
    group_label: "Organization Dimensions"
    label: "Account ID"
    type: string
    sql: ${TABLE}.account_id ;;
    description: "Vitally's unique ID for the account"
  }

  dimension: csm_id {
    group_label: "Organization Dimensions"
    label: "CSM ID"
    type: string
    sql: ${TABLE}.csm_id ;;
    description: "Salesforce user ID of the CSM assigned to the organization on the reporting month."
  }

  dimension: csm_id_current {
    group_label: "Organization Dimensions"
    label: "CSM ID Current"
    type: string
    sql: ${TABLE}.csm_id_current ;;
    description: "Salesforce user ID of the CSM assigned to the organization on the current date."
  }

  dimension: account_owner_id {
    group_label: "Organization Dimensions"
    label: "Account Owner ID"
    type: string
    sql: ${TABLE}.account_owner_id ;;
    description: "Salesforce user ID of the Account Owner assigned to the organization on the reporting month."
  }

  dimension: account_owner_id_current {
    group_label: "Organization Dimensions"
    label: "Account Owner ID Current"
    type: string
    sql: ${TABLE}.account_owner_id_current ;;
    description: "Salesforce user ID of the Account Onwer assigned to the organization on the current date."
  }

  dimension: reporting_month_date {
    type: date
    sql: ${TABLE}.reporting_month ;;
    hidden: yes
  }

  dimension_group: reporting {
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reporting_month ;;
    description: "Month to which the data pertains (taken on the last available day)."
  }

  dimension: is_under_500_usd {
    group_label: "Organization Flags"
    label: "Is Under $500"
    type: yesno
    sql: ${TABLE}.is_under_500_usd ;;
    description: "A flag for organizations which have not generated more than 500 USD in a single month (relevant for churn)"
  }

  dimension: is_active_start_of_month {
    group_label: "Organization Flags"
    label: "Is Active Start of Month"
    type: yesno
    sql: ${TABLE}.is_active_start_of_month ;;
    description: "A flag that determines whether or not the organization was active at the beginning of the reporting month."
  }

  dimension: is_active_start_of_last_month {
    group_label: "Organization Flags"
    label: "Is Active Start of Last Month"
    type: yesno
    sql: ${TABLE}.is_active_start_of_last_month ;;
    description: "A flag that determines whether or not the organization was active at the beginning of the previous reporting month."
  }

  dimension: is_active_start_of_2m_ago {
    group_label: "Organization Flags"
    label: "Is Active Start of 2M Ago"
    type: yesno
    sql: ${TABLE}.is_active_start_of_2m_ago ;;
    description: "A flag that determines whether or not the organization was active at the beginning of the month, 2 months prior to the Reporting Month."
  }

  dimension: is_active_start_of_3m_ago {
    group_label: "Organization Flags"
    label: "Is Active Start of 3M Ago"
    type: yesno
    sql: ${TABLE}.is_active_start_of_3m_ago ;;
    description: "A flag that determines whether or not the organization was active at the beginning of the month, 3 months prior to the Reporting Month."
  }

  dimension: is_active_start_of_12m_ago {
    group_label: "Organization Flags"
    label: "Is Active Start of 12M Ago"
    type: yesno
    sql: ${TABLE}.is_active_start_of_12m_ago ;;
    description: "A flag that determines whether or not the organization was active at the beginning of the month, 12 months prior to the Reporting Month."
  }

  dimension: is_active_end_of_month {
    group_label: "Organization Flags"
    label: "Is Active End of Month"
    type: yesno
    sql: ${TABLE}.is_active_end_of_month ;;
    description: "A flag that determines whether or not the organization was active at the end of the reporting month."
  }

  dimension: is_churning_end_of_month {
    group_label: "Organization Flags"
    label: "Is Churning End of Month"
    type: yesno
    sql: ${TABLE}.is_churning_end_of_month ;;
    description: "A flag for organizations which are churning in the reporting month (completes their second month without SaaS revenue)."
  }

  dimension: is_churning_end_of_last_month {
    group_label: "Organization Flags"
    label: "Is Churning End of Last Month"
    type: yesno
    sql: ${TABLE}.is_churning_end_of_last_month ;;
    description: "A flag for organizations which are churning in the previous reporting month."
  }

  dimension: is_churning_end_of_2m_ago {
    group_label: "Organization Flags"
    label: "Is Churning End of 2M Ago"
    type: yesno
    sql: ${TABLE}.is_churning_end_of_2m_ago ;;
    description: "A flag for organizations which are churning in the 2 months prior the Reporting Month."
  }

  dimension: is_churning_end_of_3m_ago {
    group_label: "Organization Flags"
    label: "Is Churning End of 3M Ago"
    type: yesno
    sql: ${TABLE}.is_churning_end_of_3m_ago ;;
    description: "A flag for organizations which are churning in the 3 months prior the Reporting Month."
  }

  dimension: is_churned_end_of_month {
    group_label: "Organization Flags"
    label: "Is Churned End of Month"
    type: yesno
    sql: ${TABLE}.is_churned_end_of_month ;;
    description: "A flag for organizations which are already churned in the reporting month (have spent more than 2 months without SaaS revenue)."
  }

  dimension: is_at_risk {
    group_label: "Organization Flags"
    label: "Is At Risk"
    type: yesno
    sql: ${TABLE}.is_at_risk ;;
    description: "Flag that indicates whether or not the organization is considered 'at risk' (1 month without SaaS revenue)."
  }

  dimension: is_churn {
    group_label: "Organization Flags"
    label: "Is Churn"
    type: yesno
    sql: ${TABLE}.is_churn ;;
    description: "Flag that indicates whether or not the organization has churned (2 months without SaaS revenue)."
  }

  dimension: is_flat {
    group_label: "Organization Flags"
    label: "Is Flat"
    type: yesno
    sql: ${TABLE}.is_flat ;;
    description: "Flag that indicates whether or not the organization is considered 'flat' (stable SaaS revenue this month, indicating no growth or decline in revenue)."
  }

  dimension: is_price_down {
    group_label: "Organization Flags"
    label: "Is Price Down"
    type: yesno
    sql: ${TABLE}.is_price_down ;;
    description: "Flag that indicates whether or not the organization decreased SaaS revenue this month."
  }

  dimension: is_price_up {
    group_label: "Organization Flags"
    label: "Is Price Up"
    type: yesno
    sql: ${TABLE}.is_price_up ;;
    description: "Flag that indicates whether or not the organization increased SaaS revenue this month."
  }

  dimension: is_new_business {
    group_label: "Organization Flags"
    label: "Is New Business"
    type: yesno
    sql: ${TABLE}.is_new_business ;;
    description: "Flag that indicates whether or not the organization is flagged as 'new' (having SaaS revenue for the first time)."
  }

  dimension: is_return {
    group_label: "Organization Flags"
    label: "Is Return"
    type: yesno
    sql: ${TABLE}.is_return ;;
    description: "Flag that indicates whether or not the organization is flagged as 'returning' (returned to active SaaS this month after previously being 'at risk')."
  }

  dimension: is_win_back {
    group_label: "Organization Flags"
    label: "Is Win Back"
    type: yesno
    sql: ${TABLE}.is_win_back ;;
    description: "Flag that indicates whether or not the organization is flagged as 'won back' (won back this month after having previously churned)."
  }

  dimension: has_slack_channel {
    group_label: "CS Flags"
    label: "Has Slack Channel"
    type: yesno
    sql: ${TABLE}.has_slack_channel ;;
    description: "Defines if organization has a Slack channel in the reporting date."
  }

  dimension: has_high_risk_competitor {
    group_label: "CS Flags"
    label: "Has High Risk Competitor"
    type: yesno
    sql: ${TABLE}.has_high_risk_competitor ;;
    description: "Flag to determine whether or not the organization uses any high risk competitor across their tech stack."
  }

  dimension: has_high_risk_competitor_2m {
    group_label: "CS Flags"
    label: "Has High Risk Competitor"
    type: yesno
    sql: ${TABLE}.has_high_risk_competitor ;;
    description: "Flag to determine whether or not the organization uses any high risk competitor across their tech stack, 2 months prior to the Reporting Month."
  }

  dimension: is_protected_client {
    group_label: "CS Flags"
    label: "Has High Risk Competitor"
    type: yesno
    sql: ${TABLE}.is_protected_client ;;
    description: "Flag to determine whether or not the organization is protected (no / low risk of churning), based on the Risk score (existence of high / medium risk competitors in the tech stack) and Engagement score."
  }

  dimension: is_protected_client_2m {
    group_label: "CS Flags"
    label: "Has High Risk Competitor"
    type: yesno
    sql: ${TABLE}.is_protected_client_2m ;;
    description: "Flag to determine whether or not the organization is protected (no / low risk of churning), based on the Risk score (existence of high / medium risk competitors in the tech stack) and Engagement score, 2 months prior to the Reporting Month."
  }

  dimension: is_missing_churn_main_reason {
    group_label: "CS Flags"
    label: "Is Missing Churn Main Reason"
    type: yesno
    sql: ${TABLE}.is_missing_churn_main_reason ;;
    description: "Flag that indicates whether or not the organization is missing the CSM's churn main reason. Only returns TRUE if the organization Is Churned End of Month and Churn Main Reason is null."
  }

  dimension: is_missing_churn_sub_reason {
    group_label: "CS Flags"
    label: "Is Missing Churn Sub-Reason"
    type: yesno
    sql: ${TABLE}.is_missing_churn_sub_reason ;;
    description: "Flag that indicates whether or not the organization is missing the CSM's churn sub-reason. Only returns TRUE if the organization Is Churned End of Month and Churn Sub Reason is null."
  }

  dimension: is_golden_organization {
    group_label: "Organization Flags"
    label: "Is Golden Organization"
    type: yesno
    sql: ${TABLE}.is_golden_organization ;;
    description: "Boolean field displaying TRUE when an organization is 'Golden' on the final day of the month."
  }

  dimension: is_golden_organization_12m {
    group_label: "Organization Flags"
    label: "Is Golden Organization 12M"
    type: yesno
    sql: ${TABLE}.is_golden_organization_12m ;;
    description: "Defines if organization had Golden status, 12 months prior to the Reporting Month."
  }

  dimension: had_escalations_previous_month {
    group_label: "Organization Flags"
    label: "Had Escalations Previous Month"
    type: yesno
    sql: ${TABLE}.had_escalations_previous_month ;;
    description: "Defines if the organization had escalations in the previous month."
  }

  dimension: had_escalations_3m_ago {
    group_label: "Organization Flags"
    label: "Had Escalations 3M Ago"
    type: yesno
    sql: ${TABLE}.had_escalations_3m_ago ;;
    description: "Defines if the organization had escalations 3 months prior to the Reporting Month."
  }

  dimension: is_surprise_churn {
    group_label: "Organization Flags"
    label: "Is Surprise Churn Baseline"
    type: yesno
    sql: ${TABLE}.is_surprise_churn ;;
    description: "Defines if the organization has a surprise churn (organization had at least 1 escalation created 3 months prior to the Reporting Month and churned within the last 4 months - including the Reporting Month)."
  }

  dimension: has_order_form {
    group_label: "Organization Flags"
    label: "Has Order Form"
    type: yesno
    sql: ${TABLE}.has_order_form ;;
    description: "Defines if organization had an active Order Form in admin in the Reporting Month."
  }

  dimension: is_high_growth_client_3m_based_on_initial_segment {
    group_label: "Organization Flags"
    label: "Is High Growth Client (3M - Based on Initial Segment)"
    type: yesno
    sql: ${TABLE}.is_high_growth_client_3m_based_on_initial_segment ;;
    description: "Flag that determines whether or not the client can be considered “high growth”, based on its’ 3-month revenue growth rate (growth_rate_3m)
    and its’ segment at the beginning of the last 3 complete months’ window"
    hidden: yes
  }

  dimension: is_high_growth_client_3m_based_on_final_segment {
    group_label: "Organization Flags"
    label: "Is High Growth Client (3M - Based on Final Segment)"
    type: yesno
    sql: ${TABLE}.is_high_growth_client_3m_based_on_final_segment ;;
    description: "Flag that determines whether or not the client can be considered “high growth”, based on its’ 3-month revenue growth rate (growth_rate_3m)
    and its’ segment at the end of the last 3 complete months’ window"
    hidden: yes
  }

  dimension: is_high_growth_client_6m_based_on_initial_segment {
    group_label: "Organization Flags"
    label: "Is High Growth Client (6M - Based on Initial Segment)"
    type: yesno
    sql: ${TABLE}.is_high_growth_client_6m_based_on_initial_segment ;;
    description: "Flag that determines whether or not the client can be considered “high growth”, based on its’ 6-month
    revenue growth rate (growth_rate_6m) and its’ segment at the beginning of the last 6 complete months’ window"
    hidden: yes
  }

  dimension: is_high_growth_client_6m_based_on_final_segment {
    group_label: "Organization Flags"
    label: "Is High Growth Client (6M - Based on Final Segment)"
    type: yesno
    sql: ${TABLE}.is_high_growth_client_6m_based_on_final_segment ;;
    description: "Flag that determines whether or not the client can be considered “high growth”, based on its’ 6-month revenue growth rate (growth_rate_3m)
    and its’ segment at the end of the last 6 complete months’ window"
    hidden: yes
  }

  dimension: is_high_growth_client_12m_based_on_initial_segment {
    group_label: "Organization Flags"
    label: "Is High Growth Client (12M - Based on Initial Segment)"
    type: yesno
    sql: ${TABLE}.is_high_growth_client_12m_based_on_initial_segment ;;
    description: "Flag that determines whether or not the client can be considered “high growth”, based on its’
    12-month revenue growth rate (growth_rate_12m) and its’ segment at the beginning of the last 12 complete
    months’ window (csm_client_segment_12m)"
    hidden: yes
  }

  dimension: is_high_growth_client_12m_based_on_final_segment {
    group_label: "Organization Flags"
    label: "Is High Growth Client (12M - Based on Final Segment)"
    type: yesno
    sql: ${TABLE}.is_high_growth_client_12m_based_on_final_segment ;;
    description: "Flag that determines whether or not the client can be considered “high growth”, based on its’ 12-month revenue growth rate (growth_rate_3m)
    and its’ segment at the end of the last 12 complete months’ window"
    hidden: yes
  }

  dimension: is_deel_advocate {
    group_label: "Organization Flags"
    label: "Is Deel Advocate"
    type: yesno
    sql: ${TABLE}.is_deel_advocate ;;
    description: "Defines if organization is deel advocate in the Reporting Month."
  }

  dimension: is_payspace_organization {
    group_label: "Organization Flags"
    label: "Is PaySpace Organization"
    type: yesno
    sql: ${TABLE}.is_payspace_organization ;;
    description: "Defines if organization only has revenue for the LP product (PaySpace)."
  }

  dimension: was_payspace_organization_2m {
    group_label: "Organization Flags"
    label: "Was PaySpace Organization 2M"
    type: yesno
    sql: ${TABLE}.was_payspace_organization_2m ;;
    description: "Defines if organization only had revenue for the LP product (PaySpace), 2 months prior to the Reporting Month."
  }

  dimension: was_payspace_organization_12m {
    group_label: "Organization Flags"
    label: "Was PaySpace Organization 12M"
    type: yesno
    sql: ${TABLE}.was_payspace_organization_12m ;;
    description: "Defines if organization only had revenue for the LP product (PaySpace), 12 months prior to the Reporting Month."
  }

  dimension: saas_revenue_activity_type {
    group_label: "Organization Dimensions"
    label: "SaaS Revenue Activity Type"
    type: string
    sql: ${TABLE}.saas_revenue_activity_type ;;
    description: "This field describes the status of an organization's SaaS revenue activity.
    It categorizes organizations monthly based on their SaaS revenue patterns into the following types:

    *Pre-SaaS: The organization hasn't generated any SaaS revenue yet.
    *New Business: The organization has generated its first SaaS revenue.
    *At Risk: The organization has stopped generating SaaS revenue for the first month or is in the first month without revenue and the month is not over yet.
    *Churn: The organization has not generated SaaS revenue for two consecutive months.
    *Churned: The organization has not generated SaaS revenue for more than two months.
    *Flat: The organization's SaaS revenue is the same as the previous month.
    *Price Up: The organization's SaaS revenue has increased compared to the previous month.
    *Price Down: The organization's SaaS revenue has decreased compared to the previous month.
    *Win Back: The organization has returned to generating SaaS revenue after being churned.
    *Return: The organization has returned to generating SaaS revenue after being at risk."
  }

  dimension: client_engagement_status {
    group_label: "CS Dimensions"
    label: "Client Engagement Status"
    type: string
    sql: ${TABLE}.client_engagement_status ;;
    description: "The engagement status of the organization in the Reporting Month."
    hidden: yes
  }

  dimension: client_engagement_status_2m {
    group_label: "CS Dimensions"
    label: "Client Engagement Status 2M"
    type: string
    sql: ${TABLE}.client_engagement_status_2m ;;
    description: "The engagement status of the organization 2 months prior to the Reporting Month."
    hidden: yes
  }

  dimension: csm_engagement_framework_status {
    group_label: "CS Dimensions"
    label: "CSM Engagement Framework Status"
    type: string
    sql: ${TABLE}.csm_engagement_framework_status ;;
    description: "Classifies the Client's engagement level into a the CSM Engagement Framework categories to be used as an evaluation of CSM's portfolio concentration."
  }

  dimension: csm_engagement_framework_status_2m {
    group_label: "CS Dimensions"
    label: "CSM Engagement Framework Status 2M"
    type: string
    sql: ${TABLE}.csm_engagement_framework_status_2m ;;
    description: "Classifies the Client's engagement level into a the CSM Engagement Framework categories to be used as an evaluation of CSM's portfolio concentration, 2 months prior to the Reporting Month."
  }

  dimension: engagement_strength {
    group_label: "CS Dimensions"
    label: "Engagement Strength"
    type: string
    sql: ${TABLE}.engagement_strength ;;
    description: "Classification of the level of engagement strength for each Organization between 'Disengaged', 'Low Engagement', 'High Engagement' and 'Slack Engagement'."
    hidden: yes
  }

  dimension: engagement_strength_2m {
    group_label: "CS Dimensions"
    label: "Engagement Strength 2M"
    type: string
    sql: ${TABLE}.engagement_strength_2m ;;
    description: "Classification of the level of engagement strength for each Organization between 'Disengaged', 'Low Engagement', 'High Engagement' and 'Slack Engagement', 2 months prior to the Reporting Month."
    hidden: yes
  }

  dimension: csm_client_segment {
    group_label: "Organization Dimensions"
    label: "CSM Client Segment"
    type: string
    sql: ${TABLE}.csm_client_segment ;;
    description: "Organization CSM segment at the reporting date."
  }

  dimension: csm_client_segment_current {
    group_label: "Organization Dimensions"
    label: "CSM Client Segment Current"
    type: string
    sql: ${TABLE}.csm_client_segment_current ;;
    description: "Organization CSM segment at the current date."
  }

  dimension: csm_client_segment_12m {
    group_label: "Organization Dimensions"
    label: "CSM Client Segment 12M"
    type: string
    sql: ${TABLE}.csm_client_segment_12m ;;
    description: "Organization CSM segment at the current date."
  }

  dimension: csm_journey {
    group_label: "CS Dimensions"
    label: "CSM Journey"
    type: string
    sql: ${TABLE}.csm_journey ;;
    description: "Organization CSM journey at the reporting date."
  }

  dimension: csm_journey_current {
    group_label: "CS Dimensions"
    label: "CSM Journey Current"
    type: string
    sql: ${TABLE}.csm_journey_current ;;
    description: "Organization CSM journey at the current date."
  }

  dimension: churn_main_reason_current {
    group_label: "Organization Dimensions"
    label: "Churn Main Reason Current"
    type: string
    sql: ${TABLE}.churn_main_reason_current ;;
    description: "Latest Churn Main Reason attributed by the CSM to the organization."
  }

  dimension: churn_sub_reason_current {
    group_label: "Organization Dimensions"
    label: "Churn Sub-Reason Current"
    type: string
    sql: ${TABLE}.churn_sub_reason_current ;;
    description: "Latest Churn Sub-Reason attributed by the CSM to the organization."
  }

  dimension: csm_name {
    group_label: "Organization Dimensions"
    label: "CSM Name"
    type: string
    sql: ${TABLE}.csm_name ;;
    description: "Name of the CSM assigned to the organization at the reporting date."
  }

  dimension: csm_name_current {
    group_label: "Organization Dimensions"
    label: "CSM Name Current"
    type: string
    sql: ${TABLE}.csm_name_current ;;
    description: "Name of the CSM assigned to the organization at the current date."
  }

  dimension: csm_manager_name {
    group_label: "Organization Dimensions"
    label: "CSM Manager Name"
    type: string
    sql: ${TABLE}.csm_manager_name ;;
    description: "Name of the manager of the CSM assigned to the organization at the reporting date."
  }

  dimension: csm_manager_name_current {
    group_label: "Organization Dimensions"
    label: "CSM Manager Name Current"
    type: string
    sql: ${TABLE}.csm_manager_name_current ;;
    description: "Name of the manager of the CSM assigned to the organization at the current date."
  }

  dimension: saas_generating_primary_product_codes {
    group_label: "Organization Dimensions"
    label: "SaaS Generating Primary Product Codes"
    type: string
    sql: ${TABLE}.saas_generating_primary_product_codes ;;
    description: "List of all the primary product codes that are generating revenue for the organization in the month of the Reporting Month."
  }

  dimension: saas_generating_primary_product_codes_2m {
    group_label: "Organization Dimensions"
    label: "SaaS Generating Primary Product Codes 2M"
    type: string
    sql: ${TABLE}.saas_generating_primary_product_codes_2m ;;
    description: "List of all the primary product codes that are generating revenue for the organization, 2 months prior to the Reporting Month."
  }

  dimension: saas_generating_primary_product_codes_12m {
    group_label: "Organization Dimensions"
    label: "SaaS Generating Primary Product Codes 12M"
    type: string
    sql: ${TABLE}.saas_generating_primary_product_codes_12m ;;
    description: "List of all the primary product codes that are generating revenue for the organization, 12 months prior to the Reporting Month."
  }

  dimension: account_owner_name {
    group_label: "Organization Dimensions"
    label: "Account Owner Name"
    type: string
    sql: ${TABLE}.account_owner_name ;;
    description: "Name of the Account Owner assigned to the organization at the reporting date."
  }

  dimension: account_owner_name_current {
    group_label: "Organization Dimensions"
    label: "Account Owner Name Current"
    type: string
    sql: ${TABLE}.account_owner_name_current ;;
    description: "Name of the Account Owner assigned to the organization at the current date."
  }

  dimension: sales_role_account_owner {
    group_label: "Organization Dimensions"
    label: "Sales Role Account Owner"
    type: string
    sql: ${TABLE}.sales_role_account_owner ;;
    description: "Sales role of the Account Owner assigned to the organization at the reporting date."
  }

  dimension: sales_role_account_owner_current {
    group_label: "Organization Dimensions"
    label: "Sales Role Account Owner Current"
    type: string
    sql: ${TABLE}.sales_role_account_owner_current ;;
    description: "Sales role of the Account Owner assigned to the organization at the current date."
  }

  dimension: revenue_usd_ {
    group_label: "Organization Dimensions"
    label: "Revenue USD"
    type: number
    sql: ${TABLE}.revenue_usd ;;
    description: "Organization's revenue (USD) in the Reporting Month."
    value_format_name: usd_0
  }

  dimension: revenue_usd_0m_ {
    group_label: "Organization Dimensions"
    label: "Revenue USD 0M"
    type: number
    sql: ${TABLE}.revenue_usd_0m ;;
    description: "Total revenue at the Reporting Month, only for organizations that had revenue 12 months before the Reporting Month."
    value_format_name: usd_0
    hidden: yes
  }

  dimension: revenue_usd_1m_ {
    group_label: "Organization Dimensions"
    label: "Revenue USD 1M"
    type: number
    sql: ${TABLE}.revenue_usd_1m ;;
    description: "Organization's revenue (USD) in the previous month."
    value_format_name: usd_0
    hidden: yes
  }

  dimension: revenue_usd_12m_ {
    group_label: "Organization Dimensions"
    label: "Revenue USD 12M"
    type: number
    sql: ${TABLE}.revenue_usd_12m ;;
    description: "Organization's revenue (USD) in the 12th prior month."
    value_format_name: usd_0
    hidden: yes
  }

  dimension: saas_revenue_usd_ {
    group_label: "Organization Dimensions"
    label: "SaaS Revenue USD"
    type: number
    sql: ${TABLE}.saas_revenue_usd ;;
    description: "Organization's SaaS revenue (USD) in the Reporting Month."
    value_format_name: usd_0
  }

  dimension: saas_revenue_usd_0m_ {
    group_label: "Organization Dimensions"
    label: "SaaS Revenue USD 0M"
    type: number
    sql: ${TABLE}.saas_revenue_usd_0m ;;
    description: "SaaS revenue at the Reporting Month, only for organizations that had revenue 12 months before the Reporting Month."
    value_format_name: usd_0
  }

  dimension: saas_revenue_usd_1m_ {
    group_label: "Organization Dimensions"
    label: "SaaS Revenue USD 1M"
    type: number
    sql: ${TABLE}.saas_revenue_usd_1m ;;
    description: "Organization's SaaS revenue (USD) in the previous month."
    value_format_name: usd_0
    hidden: yes
  }

  dimension: saas_revenue_usd_12m_ {
    group_label: "Organization Dimensions"
    label: "SaaS Revenue USD 12M"
    type: number
    sql: ${TABLE}.saas_revenue_usd_12m ;;
    description: "Organization's SaaS revenue (USD) in the 12th prior month."
    value_format_name: usd_0
  }

  dimension: mrr_mom_ {
    group_label: "Organization Dimensions"
    label: "MRR MoM"
    type: number
    sql: ${TABLE}.mrr_mom ;;
    description: "Reflects SaaS revenue compared to the previous month."
    value_format_name: usd_0
    hidden: yes
  }

  dimension: mrr_new_mom_ {
    group_label: "Organization Dimensions"
    label: "MRR New MoM"
    type: number
    sql: ${TABLE}.mrr_new_mom ;;
    description: "SaaS MRR gained from new business, reflecting revenue from new SaaS orgs/products compared to the previous month."
    value_format_name: usd_0
    hidden: yes
  }

  dimension: mrr_expanded_mom_ {
    group_label: "Organization Dimensions"
    label: "MRR Expanded MoM"
    type: number
    sql: ${TABLE}.mrr_expanded_mom ;;
    description: "SaaS MRR expansion among existing customers compared to the previous month."
    value_format_name: usd_0
    hidden: yes
  }

  dimension: mrr_contracted_mom_ {
    group_label: "Organization Dimensions"
    label: "MRR Contracted MoM"
    type: string
    sql: ${TABLE}.mrr_contracted_mom ;;
    description: "SaaS MRR reduction from current customers compared to the previous month."
    value_format_name: usd_0
    hidden: yes
  }

  dimension: mrr_at_risk_mom_ {
    group_label: "Organization Dimensions"
    label: "MRR At Risk MoM"
    type: number
    sql: ${TABLE}.mrr_at_risk_mom ;;
    description: "SaaS MRR flagged as at risk, indicating revenue from orgs/products at risk compared to the previous month."
    value_format_name: usd_0
    hidden: yes
  }

  dimension: mrr_returned_mom_ {
    group_label: "Organization Dimensions"
    label: "MRR Returned MoM"
    type: number
    sql: ${TABLE}.mrr_returned_mom ;;
    description: "SaaS MRR returned, reflecting revenue from organizations/products that returned to active SaaS this month after previously being at risk. Compared to the previous month."
    value_format_name: usd_0
    hidden: yes
  }

  dimension: mrr_won_back_mom_ {
    group_label: "Organization Dimensions"
    label: "MRR Won Back MoM"
    type: number
    sql: ${TABLE}.mrr_won_back_mom ;;
    description: "SaaS MRR regained from won-back organizations/products, compared to the previous month."
    value_format_name: usd_0
    hidden: yes
  }

  dimension: mrr_churned_mom_ {
    group_label: "Organization Dimensions"
    label: "MRR Churned MoM"
    type: number
    sql: ${TABLE}.mrr_churned_mom ;;
    description: "SaaS MRR lost due to organizations/products churned, compared to the previous month."
    value_format_name: usd_0
    hidden: yes
  }

  dimension: mrr_expanded_yoy_ {
    group_label: "Organization Dimensions"
    label: "MRR Expanded YoY"
    type: number
    sql: ${TABLE}.mrr_expanded_yoy ;;
    description: "Expanded SaaS MRR, reflecting the growth in SaaS revenue from existing customers over the past year. Only applies to organizations generating SaaS Revenue 12 months before the Reporting Month."
    value_format_name: usd_0
    hidden: yes
  }

  dimension: mrr_cross_sell_yoy_ {
    group_label: "Organization Dimensions"
    label: "MRR Cross-Sell YoY"
    type: number
    sql: ${TABLE}.mrr_cross_sell_yoy ;;
    description: "Added / Cross-Sell SaaS MRR, indicating an increase in SaaS revenue due to the addition of a new primary product from active organizations over the past year. Only applies to organizations generating SaaS Revenue 12 months before the Reporting Month."
    value_format_name: usd_0
    hidden: yes
  }

  dimension: mrr_churned_yoy_ {
    group_label: "Organization Dimensions"
    label: "MRR Churned YoY"
    type: number
    sql: ${TABLE}.mrr_churned_yoy ;;
    description: "SaaS revenue lost from organizations/products that churned by the end of this month, based on their revenue 12 months ago. Represents MRR churned year-over-year. Only applies to organizations generating SaaS Revenue 12 months before the Reporting Month."
    value_format_name: usd_0
    hidden: yes
  }

  dimension: mrr_contracted_yoy_ {
    group_label: "Organization Dimensions"
    label: "MRR Contracted YoY"
    type: number
    sql: ${TABLE}.mrr_contracted_yoy ;;
    description: "Contracted SaaS MRR, indicating a decrease in SaaS revenue from active organizations/products over the past year. Only applies to organizations generating SaaS Revenue 12 months before the Reporting Month."
    value_format_name: usd_0
    hidden: yes
  }

  dimension: engagement_window_length {
    group_label: "CS Dimensions"
    label: "Engagement Window Length"
    type: number
    sql: ${TABLE}.engagement_window_length ;;
    description: "Number of days which an Organization needs to have without any activity in Gainsight to be considered as disengaged. It's based on the assigned CSM segment and last month SaaS revenue."
  }

  dimension: csm_engagement_framework_score_ {
    group_label: "CS Dimensions"
    label: "CSM Engagement Framework Score"
    type: number
    sql: ${TABLE}.csm_engagement_framework_score ;;
    description: "Classifies the Client's engagement level into the CSM Engagement Framework scores to be used as an evaluation of CSM's portfolio concentration."
  }

  dimension: csm_engagement_framework_score_2m_ {
    group_label: "CS Dimensions"
    label: "CSM Engagement Framework Score 2M"
    type: number
    sql: ${TABLE}.csm_engagement_framework_score_2m ;;
    description: "Classifies the Client's engagement level 2 months prior to the Reporting Month into the CSM Engagement Framework scores to be used as an evaluation of CSM's portfolio concentration."
  }

  dimension: days_since_last_activity {
    group_label: "CS Dimensions"
    label: "Days Since Last Activity"
    type: number
    sql: ${TABLE}.days_since_last_activity ;;
    description: "Number of days between the the engagement qualifying activity recorded in Gainsight, before the reporting date."
  }

  dimension: days_since_last_non_email_activity {
    group_label: "CS Dimensions"
    label: "Days Since Last Non-Email Activity"
    type: number
    sql: ${TABLE}.days_since_last_non_email_activity ;;
    description: "Number of days between the the engagement qualifying activity recorded in Gainsight that is not of type 'Email', before the reporting date."
  }

  dimension: data_score_ {
    group_label: "CS Dimensions"
    label: "Data Score"
    type: number
    sql: ${TABLE}.data_score ;;
    description: "Score for tech stack data availability and accuracy (1 point for each of the 5 tech stack fields, if correctly filled in)."
    hidden: yes
  }

  dimension: data_score_2m_ {
    group_label: "CS Dimensions"
    label: "Data Score 2M"
    type: number
    sql: ${TABLE}.data_score_2m ;;
    description: "Score for tech stack data availability and accuracy (1 point for each of the 5 tech stack fields, if correctly filled in), 2 months prior to the Reporting Month."
    hidden: yes
  }

  dimension: risk_score_ {
    group_label: "CS Dimensions"
    label: "Risk Score"
    type: number
    sql: ${TABLE}.risk_score ;;
    description: "Score for (lack of) churn risk (1 point for each of the 4 tech stack fields (ATS field is not included in the Risk Score), if they are not one of the main competitors)."
    hidden: yes
  }

  dimension: risk_score_2m_ {
    group_label: "CS Dimensions"
    label: "Risk Score 2M"
    type: number
    sql: ${TABLE}.risk_score_2m ;;
    description: "Score for (lack of) churn risk (1 point for each of the 4 tech stack fields (ATS field is not included in the Risk Score), if they are not one of the main competitors), 2 months prior to the Reporting Month."
    hidden: yes
  }

  dimension: consolidation_score_ {
    group_label: "CS Dimensions"
    label: "Consolidation Score"
    type: number
    sql: ${TABLE}.consolidation_score ;;
    description: "Score for the CSM's tech stack consolidation efforts. 1 point is attributed if there are no high risk competitors (consolidation is not critical) or if there are 1 or more products with a high risk competitor, with an existing opportunity to consolidate (even if the opportunity has already been closed). Otherwise, 0 points are attributed."
    hidden: yes
  }

  dimension: consolidation_score_2m_ {
    group_label: "CS Dimensions"
    label: "Consolidation Score 2M"
    type: number
    sql: ${TABLE}.consolidation_score_2m ;;
    description: "Score for the CSM's tech stack consolidation efforts. 1 point is attributed if there are no high risk competitors (consolidation is not critical) or if there are 1 or more products with a high risk competitor, with an existing opportunity to consolidate (even if the opportunity has already been closed). Otherwise, 0 points are attributed. Reflecting the information for 2 months prior to the Reporting Month."
    hidden: yes
  }

  dimension: tech_stack_score_ {
    group_label: "CS Dimensions"
    label: "Tech Stack Score"
    type: number
    sql: ${TABLE}.tech_stack_score ;;
    description: "Final tech stack score, consisting of the sum of the data_score and risk_score."
    hidden: yes
  }

  dimension: tech_stack_score_2m_ {
    group_label: "CS Dimensions"
    label: "Tech Stack Score 2M"
    type: number
    sql: ${TABLE}.tech_stack_score_2m ;;
    description: "Final tech stack score, consisting of the sum of the data_score and risk_score, 2 months prior to the Reporting Month."
    hidden: yes
  }

  dimension: total_golden_points {
    group_label: "Organization Dimensions"
    label: "Total Golden Points"
    type: number
    sql: ${TABLE}.total_golden_points ;;
    description: "Total Golden Deel points for an organization on the final day of the month."
  }

  dimension: golden_threshold {
    group_label: "Organization Dimensions"
    label: "Golden Threshold"
    type: number
    sql: ${TABLE}.golden_threshold ;;
    description: "Number of points required to reach golden status."
  }

  dimension: total_escalations_ {
    group_label: "CS Dimensions"
    label: "Total Escalations"
    type: number
    sql: ${TABLE}.total_escalations ;;
    description: "Total count of escalations created in the Reporting Month."
  }

  dimension: total_escalations_1m_ {
    group_label: "CS Dimensions"
    label: "Total Escalations 1M"
    type: number
    sql: ${TABLE}.total_escalations_1m ;;
    description: "Total count of escalations created in the previous Reporting Month."
  }

  dimension: total_escalations_2m_ {
    group_label: "CS Dimensions"
    label: "Total Escalations 2M"
    type: number
    sql: ${TABLE}.total_escalations_2m ;;
    description: "Total count of escalations created 2 months prior to the Reporting Month."
  }

  dimension: total_escalations_3m_ {
    group_label: "CS Dimensions"
    label: "Total Escalations 3M"
    type: number
    sql: ${TABLE}.total_escalations_3m ;;
    description: "Total count of escalations created 3 months prior to the Reporting Month."
  }

  dimension: cumulative_total_escalations_6m_rolling_ {
    group_label: "CS Dimensions"
    label: "Cumulative Total Escalations (6M Rolling)"
    type: number
    sql: ${TABLE}.cumulative_total_escalations_6m_rolling ;;
    description: "Total count of escalations created within 6 months (and including) of the Reporting Month."
  }

  dimension: open_escalations_ {
    group_label: "CS Dimensions"
    label: "Open Escalations"
    type: number
    sql: ${TABLE}.open_escalations ;;
    description: "Total count of escalations that are still open as of the current date."
    hidden: yes
  }

  dimension: closed_escalations_ {
    group_label: "CS Dimensions"
    label: "Closed Escalations"
    type: number
    sql: ${TABLE}.closed_escalations ;;
    description: "Total count of escalations that are closed as of the current date."
    hidden: yes
  }

  dimension: total_days_to_close_ {
    group_label: "CS Dimensions"
    label: "Total Days to Close"
    type: number
    sql: ${TABLE}.total_days_to_close ;;
    description: "Total number of days that it takes to close escalations (difference between sla_starting_timer and resolved_at) - used as an auxiliary field when calculating avg_days_to_close."
    hidden: yes
  }

  dimension: avg_days_to_close_ {
    group_label: "CS Dimensions"
    label: "AVG Days to Close"
    type: number
    sql: ${TABLE}.avg_days_to_close ;;
    description: "Average number of days that it takes to close an escalation (average difference between sla_starting_timer and resolved_at)."
    hidden: yes
  }

  dimension: avg_csat_score_ {
    group_label: "Organization Dimensions"
    label: "AVG CSAT Score"
    type: number
    sql: ${TABLE}.avg_csat_score ;;
    description: "Rolling average (6 months) CSAT score (1 - 5) for the organization, based on all survey answers submitted up to the Reporting Month."
    value_format_name: decimal_0
  }

  dimension: avg_csat_score_2m_ {
    group_label: "Organization Dimensions"
    label: "AVG CSAT Score 2M"
    type: number
    sql: ${TABLE}.avg_csat_score_2m ;;
    description: "Rolling average (6 months) CSAT score (1 - 5) for the organization, based on all survey answers submitted up to 2 months prior to the Reporting Month."
    value_format_name: decimal_0
  }

  dimension: num_saas_generating_primary_products_ {
    group_label: "Organization Dimensions"
    label: "Num SaaS Generating Primary Products"
    type: number
    sql: ${TABLE}.num_saas_generating_primary_products ;;
    description: "Number of SaaS revenue generating primary products increased when compared with 12 months before OR the first SaaS month if it has happened in less than 12 months."
  }

  dimension: overdue_invoices_count_ {
    group_label: "CS Dimensions"
    label: "Count Overdue Invoices"
    type: number
    sql: ${TABLE}.overdue_invoices_count ;;
    description: "Count of overdue invoices (due date in the reporting month)."
    hidden: yes
  }

  dimension: overdue_invoices_amount_ {
    group_label: "CS Dimensions"
    label: "Amount Overdue Invoices"
    type: number
    sql: ${TABLE}.overdue_invoices_amount ;;
    description: "Amount in USD of overdue invoices (due date in the reporting month)."
    value_format_name: usd_0
    hidden: yes
  }

  dimension: workers_active_start_of_month_ {
    group_label: "Organization Dimensions"
    label: "Workers Active Start of Month"
    type: number
    sql: ${TABLE}.workers_active_start_of_month ;;
    description: "The number of workers which are active at the start of the reporting month."
  }

  dimension: workers_at_risk_mom_ {
    group_label: "Organization Dimensions"
    label: "Workers At Risk MoM"
    type: number
    sql: ${TABLE}.workers_at_risk_mom ;;
    description: "Number of workers marked as at risk this month, based on stopping SaaS revenue generation for the first month. Compared to the previous month."
  }

  dimension: workers_churn_mom_ {
    group_label: "Organization Dimensions"
    label: "Workers Churn MoM"
    type: number
    sql: ${TABLE}.workers_churn_mom ;;
    description: "Number of workers who churned this month, defined as two consecutive months without SaaS revenue. Compared to the previous month."
  }

  dimension: workers_flat_mom_ {
    group_label: "Organization Dimensions"
    label: "Workers Flat MoM"
    type: number
    sql: ${TABLE}.workers_flat_mom ;;
    description: "Number of workers with the same product compared to the previous month."
  }

  dimension: workers_upgrade_mom_ {
    group_label: "Organization Dimensions"
    label: "Workers Upgrade MoM"
    type: number
    sql: ${TABLE}.workers_upgrade_mom ;;
    description: "Number of workers who upgraded to a product with higher weight (e.g., IC to EOR) this month. Compared to the previous month."
  }

  dimension: workers_downgrade_mom_ {
    group_label: "Organization Dimensions"
    label: "Workers Downgrade MoM"
    type: number
    sql: ${TABLE}.workers_downgrade_mom ;;
    description: "Number of workers who downgraded to a product with lower weight (e.g., EOR to IC) this month. Compared to the previous month."
  }

  dimension: workers_new_business_mom_ {
    group_label: "Organization Dimensions"
    label: "Workers New Business MoM"
    type: number
    sql: ${TABLE}.workers_new_business_mom ;;
    description: "Number of workers categorized as new business this month, based on generating their first SaaS revenue. Compared to the previous month."
  }

  dimension: workers_return_mom_ {
    group_label: "Organization Dimensions"
    label: "Workers Return MoM"
    type: number
    sql: ${TABLE}.workers_return_mom ;;
    description: "Number of workers whose product activity resumed this month after previously being at risk. Compared to the previous month."
  }

  dimension: workers_win_back_mom_ {
    group_label: "Organization Dimensions"
    label: "Workers Win Back MoM"
    type: number
    sql: ${TABLE}.workers_win_back_mom ;;
    description: "Number of workers whose product activity resumed this month after previously being marked as churned. Compared to the previous month."
  }

  dimension: mrr_at_risk_workers_mom_ {
    group_label: "Organization Dimensions"
    label: "MRR At Risk Workers MoM"
    type: number
    sql: ${TABLE}.mrr_at_risk_workers_mom ;;
    description: "MRR flagged as at risk, reflecting revenue from workers at risk of churn compared to the previous month."
    value_format_name: usd_0
  }

  dimension: mrr_churned_workers_mom_ {
    group_label: "Organization Dimensions"
    label: "MRR Churned Workers MoM"
    type: number
    sql: ${TABLE}.mrr_churned_workers_mom ;;
    description: "MRR lost due to workers who churned."
    value_format_name: usd_0
  }

  dimension: mrr_contracted_workers_mom_ {
    group_label: "Organization Dimensions"
    label: "MRR Contracted Workers MoM"
    type: number
    sql: ${TABLE}.mrr_contracted_workers_mom ;;
    description: "MRR reduction from current workers, indicating a decrease in revenue compared to the previous month."
    value_format_name: usd_0
  }

  dimension: mrr_expanded_workers_mom_ {
    group_label: "Organization Dimensions"
    label: "MRR Expanded Workers MoM"
    type: number
    sql: ${TABLE}.mrr_expanded_workers_mom ;;
    description: "MRR expansion among existing workers, reflecting growth in revenue compared to the previous month."
    value_format_name: usd_0
  }

  dimension: mrr_new_workers_mom_ {
    group_label: "Organization Dimensions"
    label: "MRR New Workers MoM"
    type: number
    sql: ${TABLE}.mrr_new_workers_mom ;;
    description: "MRR gained from new business, reflecting revenue from new workers compared to the previous month."
    value_format_name: usd_0
  }

  dimension: mrr_returned_workers_mom_ {
    group_label: "Organization Dimensions"
    label: "MRR Returned Workers MoM"
    type: number
    sql: ${TABLE}.mrr_returned_workers_mom ;;
    description: "MRR returned, reflecting revenue from workers who returned to active status this month after previously being at risk."
    value_format_name: usd_0
  }

  dimension: mrr_won_back_workers_mom_ {
    group_label: "Organization Dimensions"
    label: "MRR Won Back Workers MoM"
    type: number
    sql: ${TABLE}.mrr_won_back_workers_mom ;;
    description: "MRR regained from workers who were won back."
    value_format_name: usd_0
  }

  dimension: count_csqls_generated_ {
    group_label: "CS Dimensions"
    label: "Count CSQLs Generated"
    type: number
    sql: ${TABLE}.count_csqls_generated ;;
    description: "Volume of Customer Success Qualified Leads (CSQLs) generated for the organization in the Reporting Month."
    value_format_name: decimal_0
  }

  dimension: count_emails_sent_ {
    group_label: "CS Dimensions"
    label: "Count Emails Sent"
    type: number
    sql: ${TABLE}.count_emails_sent ;;
    description: "Volume of emails sent to the organization in the Reporting Month."
    value_format_name: decimal_0
  }

  dimension: count_emails_opened_ {
    group_label: "CS Dimensions"
    label: "Count Emails Opened"
    type: number
    sql: ${TABLE}.count_emails_opened ;;
    description: "Volume of emails opened by the organization in the Reporting Month."
    value_format_name: decimal_0
  }

  dimension: count_emails_clicked_ {
    group_label: "CS Dimensions"
    label: "Count Emails Clicked"
    type: number
    sql: ${TABLE}.count_emails_clicked ;;
    description: "Volume of emails clicked by the organization in the Reporting Month."
    value_format_name: decimal_0
  }

#}

}
