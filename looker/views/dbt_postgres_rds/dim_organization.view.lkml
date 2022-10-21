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
    hidden:  yes
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: admin_org_link {
    type: string
    sql: ${TABLE}."ORGANIZATION_ID"  ;;
    html: <a href="https://admin.deel.network/organizations/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.deel.com" height=16 width=16> {{ value }}</a> ;;
    label: "View Org in Admin"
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

  dimension: is_fake_org {
    type: yesno
    sql: ${TABLE}."IS_FAKE_ORG" ;;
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

  dimension: sf_onboarding_manager_name {
    type: string
    sql: ${TABLE}."SF_ONBOARDING_MANAGER_NAME" ;;
  }

  dimension: csm_tier {
    type: string
    sql: ${TABLE}."CS_CUSTOMER_TIER" ;;
  }

  dimension: main_poc_territory {
    type: string
    sql: ${TABLE}."MAIN_POC_TERRITORY" ;;
  }

  dimension: csm_id {
    type: string
    hidden:  yes
    sql: ${TABLE}."CSM_ID" ;;
  }

  dimension: sf_onboarding_manager_id {
    type: string
    hidden:  yes
    sql: ${TABLE}."SF_ONBOARDING_MANAGER_ID" ;;
  }

  dimension: account_name {
    type: string
    sql: ${TABLE}."ACCOUNT_NAME" ;;
  }

  dimension: marketing_channel_first {
    type: string
    sql: ${TABLE}."MARKETING_CHANNEL_FIRST" ;;
  }

  dimension: marketing_channel_last {
    type: string
    sql: ${TABLE}."MARKETING_CHANNEL_LAST" ;;
  }

  dimension: marketing_campaign_first {
    type: string
    sql: ${TABLE}."MARKETING_CAMPAIGN_FIRST" ;;
  }

  dimension: marketing_campaign_last {
    type: string
    sql: ${TABLE}."MARKETING_CAMPAIGN_LAST" ;;
  }

  dimension: marketing_ad_first {
    type: string
    sql: ${TABLE}."MARKETING_AD_FIRST" ;;
  }

  dimension: marketing_ad_last {
    type: string
    sql: ${TABLE}."MARKETING_AD_LAST" ;;
  }

  dimension: partner_ref_code {
    type: string
    sql: ${TABLE}."PARTNER_REF_CODE" ;;
  }

  dimension: expected_contractors {
    type: number
    sql: ${TABLE}."SUM_EXPECTED_CONTRACTORS" ;;
  }

  measure: sum_expected_contractors {
    type: sum
    sql: ${expected_contractors} ;;
  }

  dimension: expected_shield {
    type: number
    sql: ${TABLE}."SUM_EXPECTED_SHIELD" ;;
  }

  measure: sum_expected_shield {
    type: sum
    sql: ${expected_shield} ;;
  }

  dimension: expected_ftes {
    type: number
    sql: ${TABLE}."SUM_EXPECTED_FTES" ;;
  }

  measure: sum_expected_ftes {
    type: sum
    sql: ${expected_ftes} ;;
  }

  dimension: total_contracts_ever {
    type: number
    sql: ${TABLE}."TOTAL_CONTRACTS_EVER" ;;
  }

  measure: sum_total_contracts_ever {
    type: sum
    sql: ${total_contracts_ever} ;;
  }

  measure: count {
    type: count
    drill_fields: [id, legal_company_name, company_name, csm]
  }

  measure: Active_Organizations {
    type: count_distinct
    sql: ${id} ;;
    drill_fields: [id, legal_company_name, company_name, csm]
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
