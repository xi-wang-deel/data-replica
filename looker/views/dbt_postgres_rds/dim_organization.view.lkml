view: dim_organization {

  derived_table: {
    sql:
        select *
        from "DBT_POSTGRES_RDS"."DIM_ORGANIZATION"
        where total_contracts_ever > 0 or account_id is not null -- in BI show only organizations with at least 1 contract or SF account
        ;;
  }

  drill_fields: [id]

####################################
####################################
#----Sets----#
####################################
####################################

  set: standard_organization_drill {
    fields: [id, legal_company_name, company_name, csm, account_owner, company_segment, sum_mrr, admin_org_link]
  }

####################################
####################################
#----dimension----#
####################################
####################################
#{

##################
#----IDs----#
##################
#{

  dimension: id {
    primary_key: yes
    type: number
    hidden: yes
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: organization_id {
    group_label: "1) Organization Dimensions"
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: account_id {
    group_label: "1) Organization Dimensions"
    type: string
    #hidden:  yes
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: gs_company_id {
    type: string
    hidden:  yes
    sql: ${TABLE}.gs_company_id ;;
  }

  dimension: owner_id {
    group_label: "1) Organization Dimensions"
    type: string
    hidden:  yes
    sql: ${TABLE}."OWNER_ID" ;;
  }

  dimension: sf_onboarding_manager_id {
    group_label: "Onboarding details"
    hidden: yes
    type: string
    sql: ${TABLE}."SF_ONBOARDING_MANAGER_ID" ;;
  }

  dimension: csm_id {
    group_label: "1) Organization Dimensions"
    type: string
    hidden:  yes
    sql: ${TABLE}."CSM_ID" ;;
  }

  dimension: organization_payment_terms_id {
    group_label: "1) Organization Dimensions"
    type: number
    sql: ${TABLE}."ORGANIZATION_PAYMENT_TERMS_ID" ;;
  }

#}

##################
#----Strings----#
##################
#{

  dimension: organization_admin_emails {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."ORGANIZATION_ADMIN_EMAILS" ;;
  }

  dimension: team_manager_emails {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."TEAM_MANAGER_EMAILS" ;;
  }

  dimension: account_type {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."ACCOUNT_TYPE" ;;
  }

  dimension: account_owner {
    group_label: "1) Organization Dimensions"
    type: string
    #hidden:  yes
    sql: ${TABLE}."ACCOUNT_OWNER" ;;
  }

  dimension: account_owner_email {
    group_label: "1) Organization Dimensions"
    type: string
    #hidden:  yes
    sql: ${TABLE}."ACCOUNT_OWNER_EMAIL" ;;
  }

  dimension: company_name {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: legal_company_name {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."LEGAL_COMPANY_NAME" ;;
  }

  dimension: legal_company_name_clean {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."LEGAL_COMPANY_NAME_CLEAN" ;;
  }

  dimension: domain {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."DOMAIN" ;;
  }

  dimension: website {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."WEBSITE" ;;
  }

  dimension: company_type {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: billing_country_code {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."BILLING_COUNTRY_CODE" ;;
  }

  dimension: legal_entity_country_code {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_COUNTRY_CODE" ;;
  }

  dimension: legal_entity_province {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_PROVINCE" ;;
  }

  dimension: legal_entity_city {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_CITY" ;;
  }

  dimension: source {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."SOURCE" ;;
  }

  dimension: company_size {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."COMPANY_SIZE_SEGMENT" ;;
  }

  dimension: company_segment {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."COMPANY_SEGMENT" ;;
  }

  dimension: account_csm_segment {
    group_label: "1) Organization Dimensions"
    type: string
    description: "This is a field for CS team to tier/segment accounts based on ARR and company size."
    sql: ${TABLE}."ACCOUNT_CSM_SEGMENT" ;;
    alias: [organization.csm_tier, dim_organization.csm_tier]
  }

  dimension: industry {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."INDUSTRY" ;;
  }

  dimension: alliance_manager {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."ALLIANCE_MANAGER" ;;
  }

  dimension: alliance_account_name {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."ALLIANCE_ACCOUNT_NAME" ;;
  }

  dimension: csm {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."CSM" ;;
  }

  dimension: credit_control_email {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."CREDIT_CONTROL_EMAIL" ;;
  }

  dimension: sf_onboarding_manager_name {
    type: string
    group_label: "1) Organization Dimensions"
    sql: ${TABLE}."SF_ONBOARDING_MANAGER_NAME" ;;
  }

  dimension: sf_onboarding_status {
    type: string
    group_label: "1) Organization Dimensions"
    sql: ${TABLE}."SF_ONBOARDING_STATUS" ;;
  }

  dimension: sf_stage {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."SF_STAGE" ;;
  }

  dimension: main_poc_territory {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."MAIN_POC_TERRITORY" ;;
  }

  dimension: poc_first_name {
    type: string
    group_label: "1) Organization Dimensions"
    sql: ${TABLE}."POC_FIRST_NAME" ;;
  }

  dimension: poc_last_name {
    type: string
    group_label: "1) Organization Dimensions"
    sql: ${TABLE}."POC_LAST_NAME" ;;
  }

  dimension: poc_email {
    type: string
    group_label: "1) Organization Dimensions"
    sql: ${TABLE}."POC_EMAIL" ;;
  }

  dimension: poc_phone_number {
    type: string
    group_label: "1) Organization Dimensions"
    sql: ${TABLE}."POC_PHONE_NUMBER" ;;
  }

  dimension: financial_poc_email {
    type: string
    group_label: "1) Organization Dimensions"
    sql: ${TABLE}."FINANCIAL_POC_EMAIL" ;;
  }

  dimension: financial_poc_full_name {
    type: string
    group_label: "1) Organization Dimensions"
    sql: ${TABLE}."FINANCIAL_POC_FULL_NAME" ;;
  }

  dimension: csm_email {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."CSM_EMAIL" ;;
  }

  dimension: account_name {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."ACCOUNT_NAME" ;;
  }

  dimension: marketing_channel_first {
    type: string
    group_label: "Marketing details"
    sql: ${TABLE}."MARKETING_CHANNEL_FIRST" ;;
  }

  dimension: marketing_channel_last {
    type: string
    group_label: "Marketing details"
    sql: ${TABLE}."MARKETING_CHANNEL_LAST" ;;
  }

  dimension: partner_ref_code {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."PARTNER_REF_CODE" ;;
  }

  dimension: netx_description {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."NETX_DESCRIPTION";;
    description: "Description of the payment terms, example Net 30, Net 15."
  }

  dimension: netx_type {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."NETX_TYPE" ;;
    description: "To indicate the type of payment terms set,"
  }

  dimension: churn_predicted_probability {
    group_label: "1) Organization Dimensions"
    type: number
    sql: ${TABLE}.churn_predicted_probability ;;
    description: "Prediction whether an organization is going to churn in an upcoming month, either 1 or 0 (not a probability anymore)"
  }

  dimension: churn_predicted_at {
    group_label: "1) Organization Dimensions"
    type: date_time
    sql: ${TABLE}.churn_predicted_at ;;
    description: "Timestamp that the predicted churn status was recorded in our database"
  }

#}

##################
#----Numbers----#
##################
#{

  ##################
  #----General----#
  #{

  dimension: age_in_months {
    group_label: "1) Organization Dimensions"
    type: number
    sql: ${TABLE}."ORG_AGE_IN_MONTHS" ;;
    description: "Time since Organizations' First Payment to Deel"
  }

  dimension: expected_contractors {
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."SUM_EXPECTED_CONTRACTORS" ;;
  }

  dimension: expected_shield {
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."SUM_EXPECTED_SHIELD" ;;
  }

  dimension: expected_ftes {
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."SUM_EXPECTED_FTES" ;;
  }

  dimension: netx_days_until_payment_due {
    group_label: "1) Organization Dimensions"
    type: number
    sql: ${TABLE}."NETX_DAYS_UNTIL_PAYMENT_DUE" ;;
    description: "To indicate total days until a client payment becomes due, example having 15 days as a value, means that a client payment will be processed early and the client has 15 days to send the money to Deel."
  }

  dimension: number_custom_documents {
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."NUM_CUSTOM_DOCUMENTS" ;;
    description: "Number of times the organization has created a custom document using the tool created by the onboarding team"
  }

  #}

  ##################
  #----Contracts----#
  #{

  dimension: total_contracts_ever {
    group_label: "3) Contract Dimensions"
    type: number
    sql: ${TABLE}."TOTAL_CONTRACTS_EVER" ;;
  }

  dimension: total_eor_contracts_ever {
    group_label: "3) Contract Dimensions"
    type: number
    sql: ${TABLE}."TOTAL_EOR_CONTRACTS_EVER" ;;
  }

  dimension: total_bgc_contracts_ever {
    group_label: "3) Contract Dimensions"
    type: number
    sql: ${TABLE}."TOTAL_CONTRACTS_EVER_W_BGC" ;;
  }

  dimension: pctg_contracts_with_bgc {
    group_label: "3) Contract Dimensions"
    type: number
    value_format_name: percent_1
    sql: ${total_bgc_contracts_ever} / ${total_contracts_ever} ;;
  }

  dimension: total_contracts_active {
    description: "Total number of active contracts"
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."COUNT_TOTAL_CONTRACTS_ACTIVE" ;;
  }

  dimension: eor_contracts_active {
    description: "Total number of active contracts, only for EOR contracts"
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."COUNT_EOR_CONTRACTS_ACTIVE" ;;
  }

  dimension: milestone_contracts_active {
    description: "Total number of active contracts, only for milestone contracts"
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."COUNT_MILESTONE_CONTRACTS_ACTIVE" ;;
  }

  dimension: fixed_contracts_active {
    description: "Total number of active contracts, only for ongoing_time_based contracts"
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."COUNT_FIXED_CONTRACTS_ACTIVE" ;;
  }

  dimension: payg_contracts_active {
    description: "Total number of active contracts, only for pay_as_you_go_time_based and payg_tasks contracts"
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."COUNT_PAYG_CONTRACTS_ACTIVE" ;;
  }

  dimension: shielded_contracts_active {
    description: "Total number of active contracts, only for shielded contracts"
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."COUNT_SHIELDED_CONTRACTS_ACTIVE" ;;
  }

  dimension: gp_contracts_active {
    description: "Total number of active contracts, only for Global Payroll contracts"
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."COUNT_GP_CONTRACTS_ACTIVE" ;;
  }

  dimension: hris_contracts_active {
    group_label: "3) Contract Dimensions"
    description: "Total number of active contracts, only for HRIS contracts"
    type: number
    value_format: "0.00"
    sql:  ${TABLE}.count_hris_contracts_active ;;
  }

  dimension: premium_contracts_active {
    group_label: "3) Contract Dimensions"
    description: "Total number of active contracts, only for Premium IC contracts"
    type: number
    value_format: "0.00"
    sql:  ${TABLE}.count_total_contracts_active_w_premium ;;
  }

  dimension: contracts_active_w_visa {
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."COUNT_TOTAL_CONTRACTS_ACTIVE_W_WORK_VISA" ;;
  }

  dimension: number_of_equities {
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."COUNT_EQUITIES" ;;
  }

  dimension: number_of_profiles_with_equity {
    type: number
    group_label: "3) Contract Dimensions"
    sql: ${TABLE}."COUNT_PROFILES_W_EQUITY" ;;
  }

  #}

  ##################
  #----Revenue----#
  #{

  dimension: saas_revenue_latest_6months {
    group_label: "4) Revenue Dimensions"
    type: number
    sql: ${TABLE}."SAAS_REVENUE_LATEST_6MONTHS";;
    value_format_name: usd
    description: "saas revenue in past 6months"
  }

  dimension: latest_revenue_saas_diff {
    group_label: "4) Revenue Dimensions"
    description: "Change in realized SaaS revenue during the last two completed months"
    type: number
    value_format_name: usd
    sql: ${TABLE}.latest_revenue_saas_diff ;;
  }

  dimension: latest_revenue_saas_change {
    group_label: "4) Revenue Dimensions"
    description: "Percent (%) change in realized SaaS revenue during the last two completed months"
    type: number
    value_format_name: percent_2
    sql: ${TABLE}.latest_revenue_saas_change ;;
  }


  dimension: latest_revenue_change {
    group_label: "4) Revenue Dimensions"
    description: "Percent (%) change in realized revenue (all streams) during the last two completed months. This compares the sum in both months to see how large of a change the organization exhibited."
    type: number
    value_format_name: percent_2
    sql:  ${TABLE}.latest_revenue_change ;;
  }

  dimension: last_month_revenue {
    group_label: "4) Revenue Dimensions"
    description: "Revenue recorded in the last completed month, including all streams"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.last_month_revenue ;;
  }

  dimension: last_month_revenue_gp {
    group_label: "4) Revenue Dimensions"
    description: "Revenue recorded in the last completed month, including only Global Payroll revenue category"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.last_month_revenue_gp ;;
  }

  dimension: last_month_revenue_peo {
    group_label: "4) Revenue Dimensions"
    description: "Revenue recorded in the last completed month, including only PEO revenue category"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.last_month_revenue_peo ;;
  }

  dimension: last_month_revenue_saas {
    group_label: "4) Revenue Dimensions"
    description: "Revenue mapped to revenue streams where is_saas is true, and recorded in the last completed month"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.last_month_revenue_saas ;;
  }

  dimension: last_month_revenue_non_saas {
    group_label: "4) Revenue Dimensions"
    description: "Revenue mapped to revenue streams where is_saas is false, and recorded in the last completed month"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.last_month_revenue_non_saas ;;
  }

  dimension: total_revenue {
    group_label: "4) Revenue Dimensions"
    description: "Total revenue over an organization's existence. Includes all revenues streams"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.total_revenue ;;
  }

  dimension: total_revenue_saas {
    group_label: "4) Revenue Dimensions"
    description: "Total revenue for revenue steams where is_saas is true, collected through organization's existence"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.total_revenue_saas ;;
  }

  dimension: total_revenue_eor {
    group_label: "4) Revenue Dimensions"
    description: "Total revenue for EOR revenue category, collected through organization's existence"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.total_revenue_eor ;;
  }

  dimension: total_revenue_contractor {
    group_label: "4) Revenue Dimensions"
    description: "Total revenue for Contractor Fees revenue category, collected through organization's existence"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.total_revenue_contractor ;;
  }

  dimension: total_revenue_shield {
    group_label: "4) Revenue Dimensions"
    description: "Total revenue for Shield revenue category, collected through organization's existence"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.total_revenue_shield ;;
  }

  dimension: total_revenue_gp {
    group_label: "4) Revenue Dimensions"
    description: "Total revenue for Global Payroll revenue category, collected through organization's existence"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.total_revenue_gp ;;
  }

  dimension: total_revenue_peo {
    group_label: "4) Revenue Dimensions"
    description: "Total revenue for PEO revenue category, collected through organization's existence"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.total_revenue_peo ;;
  }

  dimension: total_revenue_other {
    group_label: "4) Revenue Dimensions"
    description: "Total revenue for revenue category outside of EOR, Shield, and Contractor Fees, collected through organization's existence"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.total_revenue_other ;;
  }

  #}

  ##################
  #----MRR----#
  #{

  dimension: account_initial_mrr {
    description: "The initial MRR agreed for the account when they became a customer of Deel"
    type: number
    group_label: "5) MRR Dimensions"
    value_format_name: usd
    sql: ${TABLE}.account_initial_mrr ;;
  }

  dimension: mrr {
    description: "Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month"
    type: number
    group_label: "5) MRR Dimensions"
    value_format_name: usd
    sql: ${TABLE}."SUM_MRR" ;;
  }

  dimension: eor_mrr {
    description: "Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for EOR contracts."
    type: number
    group_label: "5) MRR Dimensions"
    value_format_name: usd
    sql: ${TABLE}."SUM_EOR_MRR" ;;
  }


  dimension: milestone_mrr {
    description: "Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for Milestone IC contracts."
    type: number
    group_label: "5) MRR Dimensions"
    value_format_name: usd
    sql: ${TABLE}."SUM_MILESTONE_MRR" ;;
  }


  dimension: fixed_mrr {
    description: "Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for fixed IC contracts."
    type: number
    group_label: "5) MRR Dimensions"
    value_format_name: usd
    sql: ${TABLE}."SUM_FIXED_MRR" ;;
  }

  dimension: payg_mrr {
    description: "Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for PAYG IC contracts."
    type: number
    group_label: "5) MRR Dimensions"
    value_format_name: usd
    sql: ${TABLE}."SUM_PAYG_MRR" ;;
  }

  dimension: shield_mrr {
    description: "Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for shielded contracts or shield revenue stream."
    type: number
    group_label: "5) MRR Dimensions"
    value_format_name: usd
    sql: ${TABLE}."SUM_SHIELD_MRR" ;;
  }

  dimension: other_mrr {
    group_label: "5) MRR Dimensions"
    description: "Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for non-fixed, milestone, payg, shield and EOR contracts. "
    type: number
    value_format_name: usd
    sql:  ${TABLE}.sum_other_mrr ;;
  }

  #}

  ##################
  #----ARR----#
  #{


  dimension: total_arr {
    group_label: "6) ARR Dimensions"
    description: "Annual recurring revenue, a projects of revenue where is_arr is true. We utilize the last completed month and multiply the value by 12."
    type: number
    value_format_name: usd
    sql:  ${TABLE}.total_arr ;;
  }

  dimension: total_arr_saas {
    group_label: "6) ARR Dimensions"
    description: "Annual recurring revenue where the revenue stream has is_saas as true"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.total_arr_saas ;;
  }

  dimension: total_arr_non_saas {
    group_label: "6) ARR Dimensions"
    description: "Annual recurring revenue where the revenue stream has is_saas as false"
    type: number
    value_format_name: usd
    sql:  ${TABLE}.total_arr_non_saas ;;
  }

  #}
#}

##################
#----Booleans----#
##################
#{

  dimension: is_deel_inc {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: iff(${TABLE}."LEGAL_COMPANY_NAME_CLEAN" = 'Deel Inc', true, false) ;;
  }

  dimension: is_fake_org {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_FAKE_ORG" ;;
  }

  dimension: is_offboarding_fee_waived {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_OFFBOARDING_FEE_WAIVED" ;;
  }

  dimension: is_ea_redlining_allowed {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_EA_REDLINING_ALLOWED" ;;
  }


  dimension: is_tier_four_release {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_TFOUR_RELEASE" ;;
  }

  dimension: is_churn {
    group_label: "2) Organization Booleans"
    label: "Is Organization Churned"
    description: "Returns TRUE when the the last_saas_revenue_date for an organization is more than 2 month ago"
    type:  yesno
    sql: ${TABLE}."IS_CHURN" ;;
  }

  dimension: is_organization_churned_vitally {
    group_label: "2) Organization Booleans"
    description: "Returns TRUE when an organization has a churned_at value set in Vitally"
    type: yesno
    sql: ${TABLE}."IS_ORGANIZATION_CHURNED_VITALLY" ;;
  }

  dimension: is_ea_review_allowed {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_EA_REVIEW_ALLOWED" ;;
    description: "Whether reviewing the EA before sending to the employee is allowed or not"
  }

  dimension: ea_review_default_value {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."EA_REVIEW_DEFAULT_VALUE" ;;
    description: "Default boolean value as to whether reviewing the EA before sending to the employee is allowed or not"
  }

  dimension: is_eor_amendments_v2_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_EOR_AMENDMENTS_V2_ENABLED" ;;
    description: "Boolean value showing whether or not Amendments V2 is enabled for the organization"
  }

  dimension: has_entity_in_nam {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."HAS_ENTITY_IN_NAM" ;;
    description: "Boolean to check if the organization has an entity in Canada or the US"
  }

## Product Activation Booleans
  dimension: has_api_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."HAS_API_ENABLED" ;;
    description: "True if organization has API feature enabled on Platform"
  }

  dimension: is_eor_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: coalesce(${eor_contracts_active} > 0, false) ;;
    description: "True if organization has at least 1 EOR contract active."
  }

  dimension: is_ic_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: coalesce(${ic_contracts_active} > 0, false) ;;
    description: "True if organization has at least 1 IC contract active."
  }

  dimension: is_premium_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: coalesce(${premium_contracts_active} > 0, false) ;;
    description: "True if organization has at least 1 Premium contract active."
  }

  dimension: has_insights_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."HAS_INSIGHTS_ENABLED" ;;
    description: "True if organization has Deel Insights feature enabled on Platform"
  }

  dimension: is_deel_hr_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_DEEL_HR_ENABLED" ;;
    description: "True if organization has Deel HR enabled on Platform, as displayed in Product Activation tab in Admin"
  }

  dimension: is_global_payroll_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_GLOBAL_PAYROLL_ENABLED" ;;
    description: "True if organization has Global Payroll enabled on Platform, as displayed in Product Activation tab in Admin"
  }

  dimension: is_deel_engage_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_DEEL_ENGAGE_ENABLED" ;;
    description: "True if organization has Deel Engage enabled on Platform, as displayed in Product Activation tab in Admin"
  }

  dimension: is_deel_peo_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_DEEL_PEO_ENABLED" ;;
    description: "True if organization has Deel PEO enabled on Platform, as displayed in Product Activation tab in Admin"
  }

  dimension: is_deel_shield_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_DEEL_SHIELD_ENABLED" ;;
    description: "True if organization has Deel Shield enabled on Platform, as displayed in Product Activation tab in Admin"
  }

  dimension: has_equity {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."HAS_EQUITY" ;;
    description: "True if organization has granted equity to at least one employee"
  }

  dimension: is_gp_enabled_old {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${gp_contracts_active} > 0 ;;
    description: "True if the organization has active GP contract(s)."
  }

  dimension: has_integration {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."HAS_INTEGRATION" ;;
    description: "True if organization currently has 1+ integration that is not deleted, even if it has not been activated."
  }

  dimension: ever_had_integration {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."EVER_HAD_INTEGRATION" ;;
    description: "True if organization has ever had 1+ integration, even if it has not been activated or is deleted."
  }

  dimension: has_active_integration {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."HAS_ACTIVE_INTEGRATION" ;;
    description: "True if organization currently has 1+ activated integration that is not deleted."
  }

  dimension: ever_had_active_integration {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."EVER_HAD_ACTIVE_INTEGRATION" ;;
    description: "True if organization has ever had 1+ activated integration, even if it is deleted."
  }

  dimension: is_using_api {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."IS_USING_API" ;;
    description: "True if the organization is using API."
  }

  dimension: has_early_invoice_processing {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."HAS_EARLY_INVOICE_PROCESSING" ;;
  }

  dimension: was_eor_healthcare_ever_offered {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."WAS_EOR_HEALTHCARE_EVER_OFFERED" ;;
  }

  dimension: is_net_payment_terms {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${organization_payment_terms_id} is not null ;;
    description: "True if organization has active Net payment terms."
  }

  dimension: is_trading_company {
    group_label: "2) Organization Booleans"
    type: yesno
    sql:  ${TABLE}."IS_TRADING_COMPANY" ;;
    description: "Flag responsible to define trading companies using Trading Firm TM tag. Trading companies had contracts canceled in September23."
  }

  dimension: deel_hr_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${TABLE}."DEEL_HR_ENABLED" ;;
  }

  dimension: is_org_equity_enabled {
    group_label: "2) Organization Booleans"
    type: yesno
    description: "Boolean retuns true if org is an equity enabled org. This is only required for eor employees"
    sql: ${TABLE}."IS_ORG_EQUITY_ENABLED" ;;
  }

#}

##################
#----Dates----#
##################
#{

  dimension_group: first_deposit {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."FIRST_DEPOSIT_DATE" ;;
  }

  dimension_group: first_payment_due {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."FIRST_DUE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_payment {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."FIRST_PAYMENT_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: crediting_window_start {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."CREDITING_WINDOW_START_DT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: last_payment {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."LAST_PAYMENT_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: last_saas_revenue {
    type: time
    timeframes: [
      date,
      month
    ]
    sql: CAST(${TABLE}."LAST_SAAS_REVENUE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: max_churn_month {
    description: "Month that most recent churn event was recorded. This does not include the current incomplete month."
    type: time
    timeframes: [
      date,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.max_churn_month AS TIMESTAMP_NTZ) ;;
  }


#}

##################
#----Timestamps----#
##################
#{

  dimension_group: msa_client_first_signature {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."MSA_CLIENT_FIRST_SIGNATURE_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."CREATED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deel_hr_access_status_changed_at {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."DEEL_HR_ACCESS_STATUS_CHANGED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: ea_redlining_enabled {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."EA_REDLINING_ENABLED_DATE" ;;
  }

  dimension_group: max_discount_ic_end {
    description: "The latest discount end date per organization if the organization has an IC pricing discount applied to one of its contracts"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.max_discount_ic_end AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deel_hr_last_enabled {
    description: "Timestamp for when Deel HR was enabled for the Organization, as shown in Product Activation tab in Admin"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.deel_hr_last_enabled_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: global_payroll_last_enabled {
    description: "Timestamp for when Global Payroll was enabled for the Organization, as shown in Product Activation tab in Admin"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.global_payroll_last_enabled_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deel_engage_last_enabled {
    description: "Timestamp for when Deel Engage was enabled for the Organization, as shown in Product Activation tab in Admin"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.deel_engage_last_enabled_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deel_peo_last_enabled {
    description: "Timestamp for when Deel PEO was enabled for the Organization, as shown in Product Activation tab in Admin"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.deel_peo_last_enabled_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deel_shield_last_enabled {
    description: "Timestamp for when Deel Shield was enabled for the Organization, as shown in Product Activation tab in Admin"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.deel_shield_last_enabled_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_not_deleted_integration_installed_at {
    description: "Timestamp for the earliest integration installation for integrations that are not deleted for the Organization"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.min_not_deleted_integration_installed_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_not_deleted_integration_activated_at {
    description: "Timestamp for the earliest integration activation for integrations that are not deleted for the Organization"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.min_not_deleted_integration_activated_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: most_recent_integration_deleted_at {
    description: "Timestamp for the most recent integration deletion for the Organization"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.max_integration_deleted_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: most_recent_deleted_integration_activated_at {
    description: "Timestamp for the most recent integration activation for itnegrations that are deleted for the Organization"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.max_deleted_integration_activated_at AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: org_equity_enabled_at {
    description: "Timestamp when the org became equity enabled. This is only required for eor employees"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}.org_equity_enabled_at AS TIMESTAMP_NTZ) ;;
  }

#}


##################
#----CUSTOM dimension----#
##################
#{

  dimension: admin_org_link {
    group_label: "1) Organization Dimensions"
    type: string
    sql: ${TABLE}."ORGANIZATION_ID"  ;;
    html: <a href="https://admin.deel.network/organizations/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.deel.com" height=16 width=16> {{ value }}</a> ;;
    label: "View Org in Admin"
  }

  dimension: ic_contracts_active  {
    type: number
    group_label: "1) Organization Dimensions"
    sql: ${milestone_contracts_active} + ${fixed_contracts_active} + ${payg_contracts_active} ;;
    description: "Count of IC contracts active per organization"
  }


  dimension: is_smb_saas_revenue_latest_6months_less_than_50 {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${saas_revenue_latest_6months} <50 and ${company_segment} = 'SMB';;
    description: "SMB organisations that generate less than $50 total saas revenue in past 6months"
  }

  dimension: is_smb_saas_revenue_latest_6months_less_than_100 {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${saas_revenue_latest_6months} <100 and ${company_segment} = 'SMB';;
    description: "SMB organisations that generate less than $150 total saas revenue in past 6months"
  }

  dimension: is_smb_saas_revenue_latest_6months_less_than_150 {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${saas_revenue_latest_6months} <150 and ${company_segment} = 'SMB';;
    description: "SMB organisations that generate less than $150 total saas revenue in past 6months"
  }

  dimension: is_new_organization {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${age_in_months} <= 3 or ${age_in_months} is null;;
    description: "CS Ops definition of new organizaton. If the first payment ever happened less than 3 months ago or if there was no first payment."
  }

  dimension: is_custom_documents_active {
    group_label: "2) Organization Booleans"
    type: yesno
    sql: ${deel_hr_enabled} and ${number_custom_documents} > 1;;
    description: "Onboarding Definition of Active Organization for Custom Documents"
  }

#}

#}






####################################
####################################
#----Measures----#
####################################
####################################
#{

##################
#----General----#
##################
#{

  measure: sum_expected_contractors {
    type: sum
    group_label: "Contract Measures"
    sql: ${expected_contractors} ;;
  }

  measure: sum_expected_shield {
    type: sum
    group_label: "Contract Measures"
    sql: ${expected_shield} ;;
  }

  measure: sum_expected_ftes {
    type: sum
    group_label: "Contract Measures"
    sql: ${expected_ftes} ;;
  }

  measure: count {
    type: count_distinct
    sql: ${id} ;;
    drill_fields: [id, legal_company_name, company_name, csm]
  }

  measure: count_ea_review_allowed {
    group_label: "EA Redlining Measures"
    type: count_distinct
    filters: [is_ea_review_allowed: "true"]
    drill_fields: [id, legal_company_name, company_name, csm]
    description: "Number of organisations where reviewing the EA before sending to the employee is allowed"
  }

  measure: count_ea_redlining_allowed {
    group_label: "EA Redlining Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: {
      field: is_ea_redlining_allowed
      value: "yes"
    }
    drill_fields: [id, legal_company_name, company_name, csm, is_ea_redlining_allowed]
  }

#}

####################################
#----Product Activation Counts----#
####################################

#{

  measure: count_orgs_with_api_enabled {
    group_label: "Product Activation Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: [has_api_enabled: "yes"]
    drill_fields: [standard_organization_drill*]
  }

  measure: count_orgs_with_deel_insights_enabled {
    group_label: "Product Activation Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: [has_insights_enabled: "yes"]
    drill_fields: [standard_organization_drill*]
  }

  measure: count_orgs_with_eor_enabled {
    group_label: "Product Activation Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: [is_eor_enabled: "yes"]
    drill_fields: [standard_organization_drill*]
  }

  measure: count_orgs_with_ic_enabled {
    group_label: "Product Activation Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: [is_ic_enabled: "yes"]
    drill_fields: [standard_organization_drill*]
  }

  measure: count_orgs_with_premium_enabled {
    group_label: "Product Activation Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: [is_premium_enabled: "yes"]
    drill_fields: [standard_organization_drill*]
  }

  measure: count_orgs_with_deel_hr_enabled {
    group_label: "Product Activation Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: [is_deel_hr_enabled: "yes"]
    drill_fields: [standard_organization_drill*]
  }

  measure: count_orgs_with_global_payroll_enabled {
    group_label: "Product Activation Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: [is_global_payroll_enabled: "yes"]
    drill_fields: [standard_organization_drill*]
  }

  measure: count_orgs_with_deel_engage_enabled {
    group_label: "Product Activation Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: [is_deel_engage_enabled: "yes"]
    drill_fields: [standard_organization_drill*]
  }

  measure: count_orgs_with_deel_peo_enabled {
    group_label: "Product Activation Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: [is_deel_peo_enabled: "yes"]
    drill_fields: [standard_organization_drill*]
  }

  measure: count_orgs_with_deel_shield_enabled {
    group_label: "Product Activation Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: [is_deel_shield_enabled: "yes"]
    drill_fields: [standard_organization_drill*]
  }

  measure: counts_orgs_with_equity_enabled {
    group_label: "Product Activation Measures"
    type: count_distinct
    sql: ${id} ;;
    filters: [has_equity: "yes"]
    drill_fields: [standard_organization_drill*]
  }

#}

##################
#----Contracts----#
##################
#{

  measure: sum_total_contracts_ever {
    group_label: "Contract Measures"
    type: sum
    sql: ${total_contracts_ever} ;;
  }

  measure: sum_total_eor_contracts_ever {
    group_label: "Contract Measures"
    type: sum
    sql: ${total_eor_contracts_ever} ;;
  }

  measure: sum_total_bgc_contracts_ever {
    group_label: "Contract Measures"
    type: sum
    sql: ${total_bgc_contracts_ever} ;;
  }

  measure: average_pctg_contracts_with_bgc {
    group_label: "Contract Measures"
    type: average
    value_format_name: percent_1
    sql: ${pctg_contracts_with_bgc} ;;
  }

  measure: count_eor_contracts_active {
    description: "Sum of active contracts, only for EOR contracts"
    type: sum
    group_label: "Contract Measures"
    sql: ${eor_contracts_active} ;;
  }

  measure: count_milestone_contracts_active {
    description: "Sum of active contracts, only for milestone contracts"
    type: sum
    group_label: "Contract Measures"
    sql: ${milestone_contracts_active} ;;
  }

  measure: count_total_contracts_active {
    description: "Sum of active contracts"
    type: sum
    group_label: "Contract Measures"
    sql: ${total_contracts_active} ;;
  }

  measure: count_fixed_contracts_active {
    description: "Sum of active contracts, only for ongoing_time_based contracts"
    type: sum
    group_label: "Contract Measures"
    sql: ${fixed_contracts_active} ;;
  }

  measure: count_payg_contracts_active {
    description: "Sum of active contracts, only for pay_as_you_go_time_based and payg_tasks contracts"
    type: sum
    group_label: "Contract Measures"
    sql: ${payg_contracts_active} ;;
  }

  measure: count_ic_contracts_active {
    description: "Sum of active contracts, for IC types"
    type: sum
    group_label: "Contract Measures"
    sql: ${ic_contracts_active} ;;
  }

  measure: count_shielded_contracts_active {
    description: "Sum of active contracts, only for shielded contracts"
    type: sum
    group_label: "Contract Measures"
    sql: ${shielded_contracts_active} ;;
  }

  measure: count_contracts_active_w_visa {
    type: sum
    group_label: "Contract Measures"
    sql: ${contracts_active_w_visa} ;;
  }

  measure: count_equities {
    type: sum
    group_label: "Equity Measures"
    sql: ${number_of_equities} ;;
  }

  measure: count_profiles_with_equities {
    type: sum
    group_label: "Equity Measures"
    sql: ${number_of_profiles_with_equity} ;;
  }

  measure: count_gp_contracts_active {
    description: "Sum of active contracts, only for GP contracts"
    type: sum
    group_label: "Contract Measures"
    sql: ${gp_contracts_active} ;;
  }

  measure: count_hris_contracts_active {
    description: "Sum of active contracts, only for HRIS contracts"
    type: sum
    group_label: "Contract Measures"
    sql: ${hris_contracts_active} ;;
  }

  measure: count_premium_contracts_active {
    description: "Sum of active contracts, only for premium contracts"
    type: sum
    group_label: "Contract Measures"
    sql: ${premium_contracts_active} ;;
  }

#}

##################
#----MRR----#
##################
#{

  measure: sum_initial_mrr {
    description: "Sum of initial MRR agreed for the account when they became a customer of Deel - sources from salesforce"
    type: sum
    group_label: "MRR Measures"
    value_format_name: usd
    sql: ${account_initial_mrr} ;;
  }

  measure: sum_mrr {
    description: "Sum of revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month"
    type: sum
    group_label: "MRR Measures"
    value_format_name: usd
    sql: ${mrr} ;;
  }

  measure: sum_eor_mrr {
    description: "Sum of revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for EOR contracts."
    type: sum
    group_label: "MRR Measures"
    value_format_name: usd
    sql: ${eor_mrr} ;;
  }
  measure: sum_milestone_mrr {
    description: "Sum of revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for Milestone IC contracts."
    type: sum
    group_label: "MRR Measures"
    value_format_name: usd
    sql: ${milestone_mrr} ;;
  }

  measure: sum_payg_mrr {
    description: "Sum of revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for PAYG IC contracts."
    type: sum
    group_label: "MRR Measures"
    value_format_name: usd
    sql: ${payg_mrr} ;;
  }

  measure: sum_fixed_mrr {
    description: "Sum of revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for Fixed IC contracts."
    type: sum
    group_label: "MRR Measures"
    value_format_name: usd
    sql: ${fixed_mrr} ;;
  }
  measure: sum_shield_mrr {
    description: "Sum of revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for shielded contracts or shield revenue stream."
    type: sum
    group_label: "MRR Measures"
    value_format_name: usd
    sql: ${shield_mrr} ;;
  }

  measure: sum_other_mrr {
    description: "Sum of revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for non-fixed, milestone, payg, shield and EOR contracts."
    group_label: "MRR Measures"
    type: sum
    value_format_name: usd
    sql:  ${other_mrr} ;;
  }

  measure: sum_last_month_revenue_gp {
    description: "Sum of revenue mapped recorded in the last completed month. Only for Glocal Payroll revenue category."
    group_label: "MRR Measures"
    type: sum
    value_format_name: usd
    sql:  ${last_month_revenue_gp} ;;
  }

  measure: sum_last_month_revenue_peo {
    description: "Sum of revenue mapped recorded in the last completed month. Only for PEO revenue category"
    group_label: "MRR Measures"
    type: sum
    value_format_name: usd
    sql:  ${last_month_revenue_peo} ;;
  }



#}


#}





}

view: org_with_clv {
  derived_table: {
    sql:
      select
        org.organization_id,
        avg_usd_12
      from analytics.dbt_postgres_rds.dim_organization org
      left join analytics.dbt_revenue.dim_customer_lifetime_value clv
        on org.company_size_segment = clv.company_size_segment

      ;;
  }
  dimension: organization_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.organization_id ;;
    hidden: yes
  }
  dimension: avg_usd_12 {
    type: number
    value_format: "$###,###.00"
    sql: ${TABLE}.avg_usd_12 ;;
    hidden: yes
  }
  measure: roi_1_year {
    type: sum
    value_format: "$###,###.00"
    sql: ${avg_usd_12} ;;
  }
}
