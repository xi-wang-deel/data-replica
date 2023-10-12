view: dim_organization {

  derived_table: {
    sql:
        select *
        from "DBT_POSTGRES_RDS"."DIM_ORGANIZATION"
        where total_contracts_ever > 0 or account_id is not null -- in BI show only organizations with at least 1 contract or SF account
        ;;
  }

  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: number
    hidden: yes
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: organization_admin_emails {
    type: string
    sql: ${TABLE}."ORGANIZATION_ADMIN_EMAILS" ;;
  }

  dimension: team_manager_emails {
    type: string
    sql: ${TABLE}."TEAM_MANAGER_EMAILS" ;;
  }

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

  dimension: admin_org_link {
    type: string
    sql: ${TABLE}."ORGANIZATION_ID"  ;;
    html: <a href="https://admin.deel.network/organizations/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.deel.com" height=16 width=16> {{ value }}</a> ;;
    label: "View Org in Admin"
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

  dimension: deel_hr_enabled {
    type: yesno
    sql: ${TABLE}."DEEL_HR_ENABLED" ;;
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

  dimension_group: last_saas_revenue {
    type: time
    timeframes: [
      date,
      month
    ]
    sql: CAST(${TABLE}."LAST_SAAS_REVENUE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: age_in_months {
    type: number
    sql: ${TABLE}."ORG_AGE_IN_MONTHS" ;;
    description: "Time since Organizations' First Payment to Deel"
  }

  dimension: account_id {
    type: string
    #hidden:  yes
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: account_type {
    type: string
    sql: ${TABLE}."ACCOUNT_TYPE" ;;
  }

  dimension: account_owner {
    type: string
    #hidden:  yes
    sql: ${TABLE}."ACCOUNT_OWNER" ;;
  }

  dimension: account_owner_email {
    type: string
    #hidden:  yes
    sql: ${TABLE}."ACCOUNT_OWNER_EMAIL" ;;
  }

  dimension: company_name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: legal_company_name {
    type: string
    sql: ${TABLE}."LEGAL_COMPANY_NAME" ;;
  }

  dimension: legal_company_name_clean {
    type: string
    sql: ${TABLE}."LEGAL_COMPANY_NAME_CLEAN" ;;
  }

  dimension: is_deel_inc {
    type: yesno
    sql: iff(${TABLE}."LEGAL_COMPANY_NAME_CLEAN" = 'Deel Inc', true, false) ;;
  }

  dimension: is_fake_org {
    type: yesno
    sql: ${TABLE}."IS_FAKE_ORG" ;;
  }

  dimension: is_offboarding_fee_waived {
    type: yesno
    sql: ${TABLE}."IS_OFFBOARDING_FEE_WAIVED" ;;
  }

  dimension: domain {
    type: string
    sql: ${TABLE}."DOMAIN" ;;
  }

  dimension: website {
    type: string
    sql: ${TABLE}."WEBSITE" ;;
  }

  dimension: company_type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: has_early_invoice_processing {
    type: yesno
    sql: ${TABLE}."HAS_EARLY_INVOICE_PROCESSING" ;;
  }

  dimension: is_ea_redlining_allowed {
    type: yesno
    sql: ${TABLE}."IS_EA_REDLINING_ALLOWED" ;;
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

  dimension: billing_country_code {
    type: string
    sql: ${TABLE}."BILLING_COUNTRY_CODE" ;;
  }

  dimension: legal_entity_country_code {
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_COUNTRY_CODE" ;;
  }

  dimension: legal_entity_province {
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_PROVINCE" ;;
  }

  dimension: legal_entity_city {
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_CITY" ;;
  }

  dimension: source {
    type: string
    sql: ${TABLE}."SOURCE" ;;
  }

  dimension: company_size {
    type: string
    sql: ${TABLE}."COMPANY_SIZE_SEGMENT" ;;
  }

  dimension: company_segment {
    type: string
    sql: ${TABLE}."COMPANY_SEGMENT" ;;
  }

  dimension: account_csm_segment {
    type: string
    description: "This is a field for CS team to tier/segment accounts based on ARR and company size."
    sql: ${TABLE}."ACCOUNT_CSM_SEGMENT" ;;
  }

  dimension: industry {
    type: string
    sql: ${TABLE}."INDUSTRY" ;;
  }

  dimension: owner_id {
    type: string
    hidden:  yes
    sql: ${TABLE}."OWNER_ID" ;;
  }

  dimension: alliance_manager {
    type: string
    sql: ${TABLE}."ALLIANCE_MANAGER" ;;
  }

  dimension: alliance_account_name {
    type: string
    sql: ${TABLE}."ALLIANCE_ACCOUNT_NAME" ;;
  }

  dimension: csm {
    type: string
    sql: ${TABLE}."CSM" ;;
  }

  dimension: credit_control_email {
    type: string
    sql: ${TABLE}."CREDIT_CONTROL_EMAIL" ;;
  }

  dimension: was_eor_healthcare_ever_offered {
    type: yesno
    sql: ${TABLE}."WAS_EOR_HEALTHCARE_EVER_OFFERED" ;;
  }

  dimension: sf_onboarding_manager_name {
    type: string
    group_label: "Onboarding details"
    sql: ${TABLE}."SF_ONBOARDING_MANAGER_NAME" ;;
  }

  dimension: sf_onboarding_manager_id {
    hidden: yes
    type: string
    group_label: "Onboarding details"
    sql: ${TABLE}."SF_ONBOARDING_MANAGER_ID" ;;
  }

  dimension: sf_onboarding_status {
    type: string
    group_label: "Onboarding details"
    sql: ${TABLE}."SF_ONBOARDING_STATUS" ;;
  }

  dimension: sf_stage {
    type: string
    sql: ${TABLE}."SF_STAGE" ;;
  }

  dimension: csm_tier {
    type: string
    sql: ${TABLE}."CS_CUSTOMER_TIER" ;;
  }

  dimension: main_poc_territory {
    type: string
    sql: ${TABLE}."MAIN_POC_TERRITORY" ;;
  }

  dimension: poc_first_name {
    type: string
    group_label: "POC info"
    sql: ${TABLE}."POC_FIRST_NAME" ;;
  }

  dimension: poc_last_name {
    type: string
    group_label: "POC info"
    sql: ${TABLE}."POC_LAST_NAME" ;;
  }

  dimension: poc_email {
    type: string
    group_label: "POC info"
    sql: ${TABLE}."POC_EMAIL" ;;
  }

  dimension: poc_phone_number {
    type: string
    group_label: "POC info"
    sql: ${TABLE}."POC_PHONE_NUMBER" ;;
  }

  dimension: financial_poc_email {
    type: string
    group_label: "Financial POC info"
    sql: ${TABLE}."FINANCIAL_POC_EMAIL" ;;
  }

  dimension: financial_poc_full_name {
    type: string
    group_label: "Financial POC info"
    sql: ${TABLE}."FINANCIAL_POC_FULL_NAME" ;;
  }

  dimension: csm_id {
    type: string
    hidden:  yes
    sql: ${TABLE}."CSM_ID" ;;
  }

  dimension: csm_email {
    type: string
    sql: ${TABLE}."CSM_EMAIL" ;;
  }

  dimension: account_name {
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

  dimension: marketing_campaign_first {
    type: string
    group_label: "Marketing details"
    sql: ${TABLE}."MARKETING_CAMPAIGN_FIRST" ;;
  }

  dimension: marketing_campaign_last {
    type: string
    group_label: "Marketing details"
    sql: ${TABLE}."MARKETING_CAMPAIGN_LAST" ;;
  }

  dimension: marketing_ad_first {
    type: string
    group_label: "Marketing details"
    sql: ${TABLE}."MARKETING_AD_FIRST" ;;
  }

  dimension: marketing_ad_last {
    type: string
    group_label: "Marketing details"
    sql: ${TABLE}."MARKETING_AD_LAST" ;;
  }

  dimension: partner_ref_code {
    type: string
    sql: ${TABLE}."PARTNER_REF_CODE" ;;
  }

  dimension: is_tier_four_release {
    type: yesno
    sql: ${TABLE}."IS_TFOUR_RELEASE" ;;
  }

  dimension: is_churn {
    label: "Is Organization Churned"
    description: "Returns TRUE when the the last_saas_revenue_date for an organization is more than 2 month ago"
    type:  yesno
    sql: ${TABLE}."IS_CHURN" ;;
  }

  dimension: is_organization_churned_vitally {
    description: "Returns TRUE when an organization has a churned_at value set in Vitally"
    type: yesno
    sql: ${TABLE}."IS_ORGANIZATION_CHURNED_VITALLY" ;;
  }

  dimension: is_ea_review_allowed {
    group_label: "EA Client Review"
    type: yesno
    sql: ${TABLE}."IS_EA_REVIEW_ALLOWED" ;;
    description: "Whether reviewing the EA before sending to the employee is allowed or not"
  }

  dimension: ea_review_default_value {
    group_label: "EA Client Review"
    type: yesno
    sql: ${TABLE}."EA_REVIEW_DEFAULT_VALUE" ;;
     description: "Default boolean value as to whether reviewing the EA before sending to the employee is allowed or not"
  }

  dimension: is_gp_enabled {
    type: yesno
    sql: ${gp_contracts_active} > 0 ;;
    description: "True if the organization has active GP contract(s)."
  }

  dimension: has_integration {
    type: yesno
    sql: ${TABLE}."HAS_INTEGRATION" ;;
    description: "True if organization currently has 1+ integration that is not deleted, even if it has not been activated."
  }

  dimension: ever_had_integration {
    type: yesno
    sql: ${TABLE}."EVER_HAD_INTEGRATION" ;;
    description: "True if organization has ever had 1+ integration, even if it has not been activated or is deleted."
  }

  dimension: has_active_integration {
    type: yesno
    sql: ${TABLE}."HAS_ACTIVE_INTEGRATION" ;;
    description: "True if organization currently has 1+ activated integration that is not deleted."
  }

  dimension: ever_had_active_integration {
    type: yesno
    sql: ${TABLE}."EVER_HAD_ACTIVE_INTEGRATION" ;;
    description: "True if organization has ever had 1+ activated integration, even if it is deleted."
  }

  dimension: is_using_api {
    type: yesno
    sql: ${TABLE}."IS_USING_API" ;;
    description: "True if the organization is using API."
  }

  dimension: total_contracts_active {
    type: number
     group_label: "Active contracts - dimension"
    sql: ${TABLE}."COUNT_TOTAL_CONTRACTS_ACTIVE" ;;
  }

  measure: count_total_contracts_active {
    type: sum
    group_label: "Active contracts metrics"
    sql: ${total_contracts_active} ;;
  }

  dimension: eor_contracts_active {
    type: number
     group_label: "Active contracts - dimension"
    sql: ${TABLE}."COUNT_EOR_CONTRACTS_ACTIVE" ;;
  }

  measure: count_eor_contracts_active {
    type: sum
    group_label: "Active contracts metrics"
    sql: ${eor_contracts_active} ;;
  }

  dimension: milestone_contracts_active {
    type: number
     group_label: "Active contracts - dimension"
    sql: ${TABLE}."COUNT_MILESTONE_CONTRACTS_ACTIVE" ;;
  }

  measure: count_milestone_contracts_active {
    type: sum
    group_label: "Active contracts metrics"
    sql: ${milestone_contracts_active} ;;
  }

  dimension: fixed_contracts_active {
    type: number
     group_label: "Active contracts - dimension"
    sql: ${TABLE}."COUNT_FIXED_CONTRACTS_ACTIVE" ;;
  }

  measure: count_fixed_contracts_active {
    type: sum
    group_label: "Active contracts metrics"
    sql: ${fixed_contracts_active} ;;
  }

  dimension: payg_contracts_active {
    type: number
     group_label: "Active contracts - dimension"
    sql: ${TABLE}."COUNT_PAYG_CONTRACTS_ACTIVE" ;;
  }

  ###################
  # NetX dimensions #
  ###################

  dimension: organization_payment_terms_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_PAYMENT_TERMS_ID" ;;
  }

  dimension: netx_description {
    type: string
    sql: ${TABLE}."NETX_DESCRIPTION";;
    description: "Description of the payment terms, example Net 30, Net 15."
  }

  dimension: netx_type {
    type: string
    sql: ${TABLE}."NETX_TYPE" ;;
    description: "To indicate the type of payment terms set,"
  }

  dimension: netx_days_until_payment_due {
    type: number
    sql: ${TABLE}."NETX_DAYS_UNTIL_PAYMENT_DUE" ;;
    description: "To indicate total days until a client payment becomes due, example having 15 days as a value, means that a client payment will be processed early and the client has 15 days to send the money to Deel."
  }

  dimension: is_net_payment_terms {
    type: yesno
    sql: ${organization_payment_terms_id} is not null ;;
    description: "True if organization has active Net payment terms."
  }

  measure: count_payg_contracts_active {
    type: sum
    group_label: "Active contracts metrics"
    sql: ${payg_contracts_active} ;;
  }

  dimension: shielded_contracts_active {
    type: number
     group_label: "Active contracts - dimension"
    sql: ${TABLE}."COUNT_SHIELDED_CONTRACTS_ACTIVE" ;;
  }

  measure: count_shielded_contracts_active {
    type: sum
    group_label: "Active contracts metrics"
    sql: ${shielded_contracts_active} ;;
  }

  dimension: gp_contracts_active {
    type: number
     group_label: "Active contracts - dimension"
    sql: ${TABLE}."COUNT_GP_CONTRACTS_ACTIVE" ;;
  }

  measure: count_gp_contracts_active {
    type: sum
    group_label: "Active contracts metrics"
    sql: ${gp_contracts_active} ;;
  }

  dimension: contracts_active_w_visa {
    type: number
     group_label: "Active contracts - dimension"
    sql: ${TABLE}."COUNT_TOTAL_CONTRACTS_ACTIVE_W_WORK_VISA" ;;
  }

  measure: count_contracts_active_w_visa {
    type: sum
    group_label: "Active contracts metrics"
    sql: ${contracts_active_w_visa} ;;
  }

  dimension: mrr {
    type: number
    group_label: "MRR - dimension"
    sql: ${TABLE}."SUM_MRR" ;;
  }

  measure: sum_mrr {
    type: sum
    group_label: "MRR"
    sql: ${mrr} ;;
  }

  dimension: eor_mrr {
    type: number
     group_label: "MRR - dimension"
    sql: ${TABLE}."SUM_EOR_MRR" ;;
  }

  measure: sum_eor_mrr {
    type: sum
    group_label: "MRR"
    sql: ${eor_mrr} ;;
  }

  dimension: milestone_mrr {
    type: number
     group_label: "MRR - dimension"
    sql: ${TABLE}."SUM_MILESTONE_MRR" ;;
  }

  measure: sum_milestone_mrr {
    type: sum
    group_label: "MRR"
    sql: ${milestone_mrr} ;;
  }

  dimension: fixed_mrr {
    type: number
     group_label: "MRR - dimension"
    sql: ${TABLE}."SUM_FIXED_MRR" ;;
  }

  measure: sum_fixed_mrr {
    type: sum
    group_label: "MRR"
    sql: ${fixed_mrr} ;;
  }

  dimension: payg_mrr {
    type: number
     group_label: "MRR - dimension"
    sql: ${TABLE}."SUM_PAYG_MRR" ;;
  }

  measure: sum_payg_mrr {
    type: sum
    group_label: "MRR"
    sql: ${payg_mrr} ;;
  }

  dimension: shield_mrr {
    type: number
     group_label: "MRR - dimension"
    sql: ${TABLE}."SUM_SHIELD_MRR" ;;
  }

  measure: sum_shield_mrr {
    type: sum
    group_label: "MRR"
    sql: ${shield_mrr} ;;
  }

  dimension: expected_contractors {
    type: number
    group_label: "Expected contracts from SF"
    sql: ${TABLE}."SUM_EXPECTED_CONTRACTORS" ;;
  }

  measure: sum_expected_contractors {
    type: sum
    group_label: "Expected contracts from SF"
    sql: ${expected_contractors} ;;
  }

  dimension: expected_shield {
    type: number
    group_label: "Expected contracts from SF"
    sql: ${TABLE}."SUM_EXPECTED_SHIELD" ;;
  }

  measure: sum_expected_shield {
    type: sum
    group_label: "Expected contracts from SF"
    sql: ${expected_shield} ;;
  }

  dimension: expected_ftes {
    type: number
    group_label: "Expected contracts from SF"
    sql: ${TABLE}."SUM_EXPECTED_FTES" ;;
  }

  measure: sum_expected_ftes {
    type: sum
    group_label: "Expected contracts from SF"
    sql: ${expected_ftes} ;;
  }

  dimension: total_contracts_ever {
    type: number
    sql: ${TABLE}."TOTAL_CONTRACTS_EVER" ;;
  }

  dimension: total_eor_contracts_ever {
    type: number
    sql: ${TABLE}."TOTAL_EOR_CONTRACTS_EVER" ;;
  }

  dimension: saas_revenue_latest_6months {
    type: number
    sql: ${TABLE}."SAAS_REVENUE_LATEST_6MONTHS";;
    description: "saas revenue in past 6months"
  }

  dimension: is_smb_saas_revenue_latest_6months_less_than_50 {
    type: yesno
    sql: ${saas_revenue_latest_6months} <50 and ${company_segment} = 'SMB';;
    description: "SMB organisations that generate less than $50 total saas revenue in past 6months"
  }

  dimension: is_smb_saas_revenue_latest_6months_less_than_100 {
    type: yesno
    sql: ${saas_revenue_latest_6months} <100 and ${company_segment} = 'SMB';;
    description: "SMB organisations that generate less than $150 total saas revenue in past 6months"
  }

  dimension: is_smb_saas_revenue_latest_6months_less_than_150 {
    type: yesno
    sql: ${saas_revenue_latest_6months} <150 and ${company_segment} = 'SMB';;
    description: "SMB organisations that generate less than $150 total saas revenue in past 6months"
  }

  measure: sum_total_contracts_ever {
    type: sum
    sql: ${total_contracts_ever} ;;
  }

  measure: sum_total_eor_contracts_ever {
    type: sum
    sql: ${total_eor_contracts_ever} ;;
  }

  measure: count {
    type: count_distinct
    sql: ${id} ;;
    drill_fields: [id, legal_company_name, company_name, csm]
  }

  measure: count_ea_review_allowed {
    type: count_distinct
    filters: [is_ea_review_allowed: "true"]
    drill_fields: [id, legal_company_name, company_name, csm]
    description: "Number of organisations where reviewing the EA before sending to the employee is allowed"
  }

  measure: count_ea_redlining_allowed {
    type: count_distinct
    sql: ${id} ;;
    filters: {
      field: is_ea_redlining_allowed
      value: "yes"
    }
    drill_fields: [id, legal_company_name, company_name, csm, csm_tier, is_ea_redlining_allowed]
  }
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
