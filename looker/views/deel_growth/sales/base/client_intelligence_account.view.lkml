view: client_intelligence_account {
  sql_table_name:
   -- if dev -- dev_analytics.sales.client_intelligence_account
   -- if prod -- analytics.sales.client_intelligence_account
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MIGUEL_CHAMBEL' ;;
## Created date:09/10/25;;
## Updated date:09/10/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: account_id {
    type: string
    sql: ${TABLE}.account_id ;;
    description: "Identifier for an account in Salesforce"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: account_owner_id {
    type: string
    sql: ${TABLE}.account_owner_id ;;
    description: "User ID of the account owner, mapping to Salesforce Users"
  }

  dimension: csm_id {
    type: string
    sql: ${TABLE}.csm_id ;;
    description: ""
  }

  dimension: account_main_poc_contact_id {
    type: string
    sql: ${TABLE}.account_main_poc_contact_id ;;
    description: ""
  }

  dimension: bdr_account_owner_id {
    type: string
    sql: ${TABLE}.bdr_account_owner_id ;;
    description: "BDR account owner user ID"
  }

  dimension: last_activity_id_gwc_sdr {
    type: string
    sql: ${TABLE}.last_activity_id_gwc_sdr ;;
    description: "ID of the last activity (call, meeting, email) a contact of the account had with a GWC SDR"
  }

  dimension: last_activity_id_ae {
    type: string
    sql: ${TABLE}.last_activity_id_ae ;;
    description: "ID of the last activity (call, meeting, email) a contact of the account had with an AE          "
  }

  dimension: last_activity_id_gwc {
    type: string
    sql: ${TABLE}.last_activity_id_gwc ;;
    description: "ID of the last activity (call, meeting, email) a contact of the account had with a GWC"
  }

  dimension: last_activity_id_sdr {
    type: string
    sql: ${TABLE}.last_activity_id_sdr ;;
    description: "ID of the last activity (call, meeting, email) a contact of the account had with an SDR"
  }

  dimension: account_name {
    type: string
    sql: ${TABLE}.account_name ;;
    description: "Name of an account in Salesforce"
  }

  dimension: website {
    type: string
    sql: ${TABLE}.website ;;
    description: ""
  }

  dimension: linkedin_url {
    type: string
    sql: ${TABLE}.linkedin_url ;;
    description: ""
  }

  dimension: account_industry {
    type: string
    sql: ${TABLE}.account_industry ;;
    description: "The primary industry the account operates in, based on enrichment."
  }

  dimension: region_enriched {
    type: string
    sql: ${TABLE}.region_enriched ;;
    description: "Region corresponding to the third-party country."
  }

  dimension: sub_region_enriched {
    type: string
    sql: ${TABLE}.sub_region_enriched ;;
    description: "Sub-region corresponding to the third-party country."
  }

  dimension: hq_country_iso_2_enriched {
    type: string
    sql: ${TABLE}.hq_country_iso_2_enriched ;;
    description: "Consolidated third-party country ISO code from all available sources (ZoomInfo, Duns & Bradstreet, Cognism, Crunchbase, RevOps, Salesforce)."
  }

  dimension: hq_country_name_enriched {
    type: string
    sql: ${TABLE}.hq_country_name_enriched ;;
    description: ""
  }

  dimension: segment_enriched {
    type: string
    sql: ${TABLE}.segment_enriched ;;
    description: "Segment classification based on the number of employees:
- **1. SMB1:** 1-50 employees
- **2. SMB2:** 51-200 employees
- **3. MM:** 201-2000 employees
- **4. Ent:** 2000+ employees
- **No data:** If no employee count is available."
  }

  dimension: sub_segment_enriched {
    type: string
    sql: ${TABLE}.sub_segment_enriched ;;
    description: ""
  }

  dimension: hq_country_iso_2_enriched_source {
    type: string
    sql: ${TABLE}.hq_country_iso_2_enriched_source ;;
    description: "Name of the third party tool that is the source of information of the final enriched value."
  }

  dimension: hq_country_iso_2_enriched_sources_list {
    type: string
    sql: ${TABLE}.hq_country_iso_2_enriched_sources_list ;;
    description: "List of names of the third party tools that have the same information as the final enriched value."
  }

  dimension: num_employees_enriched_source {
    type: string
    sql: ${TABLE}.num_employees_enriched_source ;;
    description: "Name of the third party tool that is the source of information of the final enriched value."
  }

  dimension: num_employees_sources_list {
    type: string
    sql: ${TABLE}.num_employees_sources_list ;;
    description: "List of names of the third party tools that have the same information as the final enriched value."
  }

  dimension: account_access_email_chain {
    type: string
    sql: ${TABLE}.account_access_email_chain ;;
    description: "List of emails of the people that are in the Account team in Salesforce and their hierarchy above(manager, direct, etc)"
  }

  dimension: csm_segment {
    type: string
    sql: ${TABLE}.csm_segment ;;
    description: "This field represents the CSM tier assigned to an organization based on its ARR, size, product usage, and strategic potential. It helps determine the level of support a client receives.
Segments can be: L1, L2, L3 & Pooled Scale combined with the segment enriched value, which could be: ENT, MM, SMB.
Overall the rules are defined as followed:
- L1: High-value accounts with ARR ≥ [$]159K
- L2: Mid-tier accounts with ARR between [$]35K and [$]159K, or accounts using PEO/GP products below [$]159K.
- L3: Smaller accounts with ARR between [$]7.5K and [$]35K, including IC-only accounts between [$]20K and [$]35K. Also accounts that have only EOR, but more than 1 contract.
- Pooled Scale: Low-ARR accounts (mostly SMB/MM) with ARR below [$]20K or [$]7.5K depending on product type (e.g., IC-only, EOR, SHIELD/COR, Deel IT). Also accounts with 1 single EOR.
The final values can be: ENT L1, ENT L2, etc. Except for Scale Pooled, which are always classified as SMB Scaled Pooled."
  }

  dimension: account_type {
    type: string
    sql: ${TABLE}.account_type ;;
    description: "'prospect' - if the account has never had any SaaS revenue
'customer' - if the account has had SaaS revenue in the last 6 months
'churned' - if the account has had SaaS revenue before, but none in the last 6 months"
  }

  dimension: account_owner_name {
    type: string
    sql: ${TABLE}.account_owner_name ;;
    description: "Name of the owner of the account in Salesforce"
  }

  dimension: csm_name {
    type: string
    sql: ${TABLE}.csm_name ;;
    description: "Name of the CSM assigned to the account in Salesforce"
  }

  dimension: renewal_status {
    type: string
    sql: ${TABLE}.renewal_status ;;
    description: ""
  }

  dimension: last_gong_call_link {
    type: string
    sql: ${TABLE}.last_gong_call_link ;;
    description: ""
  }

  dimension: last_gong_call_participants {
    type: string
    sql: ${TABLE}.last_gong_call_participants ;;
    description: ""
  }

  dimension: last_gong_call_spotlight_brief {
    type: string
    sql: ${TABLE}.last_gong_call_spotlight_brief ;;
    description: ""
  }

  dimension: last_gong_call_spotlight_next_steps {
    type: string
    sql: ${TABLE}.last_gong_call_spotlight_next_steps ;;
    description: ""
  }

  dimension: latest_funding_round_enriched {
    type: string
    sql: ${TABLE}.latest_funding_round_enriched ;;
    description: "The last type of funding"
  }

  dimension: ownership_type_enriched {
    type: string
    sql: ${TABLE}.ownership_type_enriched ;;
    description: "The type of owernship Private or Public"
  }

  dimension: active_product_list {
    type: string
    sql: ${TABLE}.active_product_list ;;
    description: "Number of products the account had revenue on in the last month"
  }

  dimension: active_product_list_6_months_ago {
    type: string
    sql: ${TABLE}.active_product_list_6_months_ago ;;
    description: "Number of products the account had revenue on between 5 and 6 months ago, for growth comparisons"
  }

  dimension: churned_sub_reason {
    type: string
    sql: ${TABLE}.churned_sub_reason ;;
    description: "Churned sub reason from Gainsight"
  }

  dimension: num_employees_enriched {
    type: string
    sql: ${TABLE}.num_employees_enriched ;;
    description: "The largest employee count from all third-party data sources."
  }

  dimension: pbc_balance_usd {
    type: number
    sql: ${TABLE}.pbc_balance_usd ;;
    description: ""
  }

  dimension: overdue_invoices {
    type: number
    sql: ${TABLE}.overdue_invoices ;;
    description: ""
  }

  dimension: overdue_amount_usd {
    type: string
    sql: ${TABLE}.overdue_amount_usd ;;
    description: "Total Amount USD of Prepaid Billing Invoices overdue"
  }

  dimension: pending_not_overdue_usd {
    type: string
    sql: ${TABLE}.pending_not_overdue_usd ;;
    description: "Prepaid Billing Invoices not yet due"
  }

  dimension: total_escalations {
    type: number
    sql: ${TABLE}.total_escalations ;;
    description: "Total number of escalations"
  }

  dimension: open_escalations {
    type: number
    sql: ${TABLE}.open_escalations ;;
    description: "Number of current open escalations"
  }

  dimension: closed_escalations {
    type: number
    sql: ${TABLE}.closed_escalations ;;
    description: "Number of closed escalations"
  }

  dimension: golden_deel_threshold {
    type: number
    sql: ${TABLE}.golden_deel_threshold ;;
    description: ""
  }

  dimension: golden_deel_points {
    type: number
    sql: ${TABLE}.golden_deel_points ;;
    description: ""
  }

  dimension: annual_revenue_enriched {
    type: number
    sql: ${TABLE}.annual_revenue_enriched ;;
    description: "The annual revenue from the company"
  }

  dimension: year_founded_enriched {
    type: number
    sql: ${TABLE}.year_founded_enriched ;;
    description: "The year in which the company was founded"
  }

  dimension: total_funding_amount_enriched {
    type: number
    sql: ${TABLE}.total_funding_amount_enriched ;;
    description: "The total amount that was funded to the company."
  }

  dimension: latest_funding_amount_enriched {
    type: number
    sql: ${TABLE}.latest_funding_amount_enriched ;;
    description: "The last value that was funded to the company"
  }

  dimension: number_of_locations_enriched {
    type: number
    sql: ${TABLE}.number_of_locations_enriched ;;
    description: "Number of countries the company is present"
  }

  dimension: employee_growth_1_year_enriched {
    type: string
    sql: ${TABLE}.employee_growth_1_year_enriched ;;
    description: "Percent of growth of number of employees in 1 year time"
  }

  dimension: employee_growth_2_year_enriched {
    type: string
    sql: ${TABLE}.employee_growth_2_year_enriched ;;
    description: "Percent of growth of number of employees in 2 years time"
  }

  dimension: total_zendesk_tickets_opened {
    type: number
    sql: ${TABLE}.total_zendesk_tickets_opened ;;
    description: "Total number of zendesk tickets opened by this organization."
  }

  dimension: open_opportunities {
    type: number
    sql: ${TABLE}.open_opportunities ;;
    description: "Number of currently open opportunities"
  }

  dimension: won_opportunities_last_90_days {
    type: number
    sql: ${TABLE}.won_opportunities_last_90_days ;;
    description: "Number of opportunities that have been won in the last 90 days"
  }

  dimension: saas_revenue_last_month {
    type: string
    sql: ${TABLE}.saas_revenue_last_month ;;
    description: "Sum of SaaS revenue in the last month"
  }

  dimension: saas_revenue_last_6_months {
    type: string
    sql: ${TABLE}.saas_revenue_last_6_months ;;
    description: "Sum of SaaS revenue in the last 6 months"
  }

  dimension: saas_revenue_6_months_ago {
    type: string
    sql: ${TABLE}.saas_revenue_6_months_ago ;;
    description: "Sum of SaaS revenue between 6 months ago and 5 months ago"
  }

  dimension: count_total_contracts_active {
    type: number
    sql: ${TABLE}.count_total_contracts_active ;;
    description: ""
  }

  dimension: count_ic_contracts_active {
    type: number
    sql: ${TABLE}.count_ic_contracts_active ;;
    description: ""
  }

  dimension: count_cor_contracts_active {
    type: number
    sql: ${TABLE}.count_cor_contracts_active ;;
    description: ""
  }

  dimension: count_peo_contracts_active {
    type: number
    sql: ${TABLE}.count_peo_contracts_active ;;
    description: ""
  }

  dimension: count_eor_contracts_active {
    type: number
    sql: ${TABLE}.count_eor_contracts_active ;;
    description: ""
  }

  dimension: count_gp_contracts_active {
    type: number
    sql: ${TABLE}.count_gp_contracts_active ;;
    description: ""
  }

  dimension: count_usp_contracts_active {
    type: number
    sql: ${TABLE}.count_usp_contracts_active ;;
    description: ""
  }

  dimension: account_priority {
    type: number
    sql: ${TABLE}.account_priority ;;
    description: ""
  }

  dimension: is_golden_organization {
    type: yesno
    sql: ${TABLE}.is_golden_organization ;;
    description: ""
  }

  dimension: first_saas_revenue_date {
    type: date
    sql: ${TABLE}.first_saas_revenue_date ;;
    description: "Date when the account first had SaaS revenue"
  }

  dimension: last_saas_revenue_date {
    type: date
    sql: ${TABLE}.last_saas_revenue_date ;;
    description: "Date when the account last had SaaS revenue"
  }

  dimension: last_gong_call_start_date {
    type: date
    sql: ${TABLE}.last_gong_call_start_date ;;
    description: ""
  }

  dimension: latest_funding_date_enriched {
    type: date
    sql: ${TABLE}.latest_funding_date_enriched ;;
    description: "The date of the last funding"
  }

  dimension: last_zendesk_ticket_created_at {
    type: date
    sql: ${TABLE}.last_zendesk_ticket_created_at ;;
    description: "Timestamp of the last zendesk ticket created by this organization."
  }

  dimension: last_scaled_pool_zendesk_ticket_created_at {
    type: date
    sql: ${TABLE}.last_scaled_pool_zendesk_ticket_created_at ;;
    description: "Timestamp of the last zendesk ticket created by this organization being in scaled pool segment."
  }

  dimension: last_cs_activity_date {
    type: date
    sql: ${TABLE}.last_cs_activity_date ;;
    description: "Date of last activity registered in cs."
  }

  dimension: last_meeting_cs_activity_date {
    type: date
    sql: ${TABLE}.last_meeting_cs_activity_date ;;
    description: "Date of the last engagement qualifying activity recorded in Gainsight, before the reporting date. Engagement qualifying activity type 'Meeting'."
  }

  dimension: last_non_email_cs_activity_date {
    type: date
    sql: ${TABLE}.last_non_email_cs_activity_date ;;
    description: "Date of last activity registered in cs that was not an email acitivity."
  }

  dimension: last_low_engagement_cs_activity_date {
    type: date
    sql: ${TABLE}.last_low_engagement_cs_activity_date ;;
    description: "Date of the last low engagement qualifying activity recorded in Gainsight, before the reporting date. Low engagement qualifying activity type names: 'Email', 'Slack/WhatsApp'."
  }

  dimension: last_high_engagement_cs_activity_date {
    type: date
    sql: ${TABLE}.last_high_engagement_cs_activity_date ;;
    description: "Date of the last high engagement qualifying activity recorded in Gainsight, before the reporting date. High engagement qualifying activity type names: 'Meeting', 'Call', 'Client Business Review', 'Success Plan & Meeting', 'Client Visit'."
  }

  dimension: last_cs_high_exec_activity_date {
    type: date
    sql: ${TABLE}.last_cs_high_exec_activity_date ;;
    description: "Date of last activity registered in cs lead by a CS director on a L1 account or lead by a CS manager on a L2 account or lead by a CSM on a L3 account."
  }

  dimension: activities_json {
    type: string
    sql: ${TABLE}.activities_json ;;
    description: ""
  }

#}

}
