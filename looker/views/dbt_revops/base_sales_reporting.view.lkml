view: base_sales_reporting {
  sql_table_name: "DBT_REVOPS"."BASE_SALES_REPORTING"
    ;;

  dimension: account_id {
    type: string
    sql: ${TABLE}."ACCOUNT_ID" ;;
  }

  dimension: rev_eor_adjusted {
    type: number
    hidden:  yes
    sql: ${TABLE}."REV_EOR_ADJUSTED" ;;
  }

  dimension: account_name {
    type: string
    sql: ${TABLE}."ACCOUNT_NAME" ;;
  }

  dimension: account_owner {
    type: string
    sql: ${TABLE}."ACCOUNT_OWNER" ;;
  }

  dimension: billing_country_code {
    type: string
    sql: ${TABLE}."BILLING_COUNTRY_CODE" ;;
  }

  dimension_group: client_signed {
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
    sql: ${TABLE}."CLIENT_SIGNED_AT" ;;
  }

  dimension: company_segment {
    type: string
    sql: ${TABLE}."COMPANY_SEGMENT" ;;
  }

  dimension: company_size_segment {
    type: string
    sql: ${TABLE}."COMPANY_SIZE_SEGMENT" ;;
  }

  dimension: contract_category {
    type: string
    sql: ${TABLE}."CONTRACT_CATEGORY" ;;
  }

  dimension_group: contract_created {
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
    sql: ${TABLE}."CONTRACT_CREATED_AT" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contract_owner_id {
    type: string
    sql: ${TABLE}."CONTRACT_OWNER_ID" ;;
  }

  dimension: contract_owner_name {
    type: string
    sql: ${TABLE}."CONTRACT_OWNER_NAME" ;;
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE" ;;
  }

  dimension_group: contractor_signed {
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
    sql: ${TABLE}."CONTRACTOR_SIGNED_AT" ;;
  }


  dimension_group: crediting_window_start {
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
    sql: CAST(${TABLE}."CREDITING_WINDOW_START_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: cs_customer_tier {
    type: string
    sql: ${TABLE}."CS_CUSTOMER_TIER" ;;
  }

  dimension: csm {
    type: string
    sql: ${TABLE}."CSM" ;;
  }

  dimension: csm_id {
    type: string
    sql: ${TABLE}."CSM_ID" ;;
  }

  dimension: current_org_owner_id {
    type: string
    sql: ${TABLE}."CURRENT_ORG_OWNER_ID" ;;
  }

  dimension: domain {
    type: string
    sql: ${TABLE}."DOMAIN" ;;
  }

  dimension_group: effective {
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
    sql: CAST(${TABLE}."EFFECTIVE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: eor_team_id {
    type: number
    sql: ${TABLE}."EOR_TEAM_ID" ;;
  }

  dimension_group: first_deposit_paid {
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
    sql: ${TABLE}."FIRST_DEPOSIT_PAID_AT" ;;
  }

  dimension_group: first_payment_at {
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
    sql: ${TABLE}."FIRST_PAYMENT_AT" ;;
  }

  dimension_group: first_payment_date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_PAYMENT_DATE" ;;
  }

  dimension: industry {
    type: string
    sql: ${TABLE}."INDUSTRY" ;;
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: is_deel_shield {
    type: yesno
    sql: ${TABLE}."IS_DEEL_SHIELD" ;;
  }

  dimension: is_fake_org {
    type: yesno
    sql: ${TABLE}."IS_FAKE_ORG" ;;
  }

  dimension: is_new_company {
    type: yesno
    sql: ${TABLE}."IS_NEW_COMPANY" ;;
  }

  dimension: is_new_company_1mth {
    type: yesno
    sql: ${TABLE}."IS_NEW_COMPANY_1MTH" ;;
  }

  dimension: is_new_contract {
    type: yesno
    sql: ${TABLE}."IS_NEW_CONTRACT" ;;
  }

  dimension: is_org_active_in_revenue_month {
    type: yesno
    sql: ${TABLE}."IS_ORG_ACTIVE_IN_REVENUE_MONTH" ;;
  }

  dimension: legal_entity_country_code {
    type: string
    sql: ${TABLE}."LEGAL_ENTITY_COUNTRY_CODE" ;;
  }

  dimension: manager {
    type: string
    sql: ${TABLE}."MANAGER" ;;
  }

  dimension: multiplier {
    type: number
    sql: ${TABLE}."MULTIPLIER" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: pricing_amount_usd {
    type: number
    sql: ${TABLE}."PRICING_AMOUNT_USD" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: quota_cntry_l_1 {
    type: string
    sql: ${TABLE}."QUOTA_CNTRY_L_1" ;;
  }

  dimension: quota_cntry_l_2 {
    type: string
    sql: ${TABLE}."QUOTA_CNTRY_L_2" ;;
  }

  dimension: quota_mgr_l_1 {
    type: string
    sql: ${TABLE}."QUOTA_MGR_L_1" ;;
  }

  dimension: quota_mgr_l_2 {
    type: string
    sql: ${TABLE}."QUOTA_MGR_L_2" ;;
  }

  dimension: quota_mgr_l_3 {
    type: string
    sql: ${TABLE}."QUOTA_MGR_L_3" ;;
  }

  dimension: region {
    type: string
    sql: ${TABLE}."REGION" ;;
  }

  dimension: revenue_activity_type {
    type: string
    sql: ${TABLE}."REVENUE_ACTIVITY_TYPE" ;;
  }

  dimension: revenue_category {
    type: string
    sql: ${TABLE}."REVENUE_CATEGORY" ;;
  }

  dimension: revenue_key {
    type: string
    sql: ${TABLE}."REVENUE_KEY" ;;
  }

  dimension: revenue_stream {
    type: string
    sql: ${TABLE}."REVENUE_STREAM" ;;
  }

  dimension: role {
    type: string
    sql: ${TABLE}."ROLE" ;;
  }

  dimension: sales_leader {
    type: string
    sql: ${TABLE}."SALES_LEADER" ;;
  }

  dimension_group: sales_revenue {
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
    sql: CAST(${TABLE}."SALES_REVENUE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: revenue {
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
    sql: CAST(${TABLE}."REVENUE_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: crediting {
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
    sql: CAST(${TABLE}."CREDITING_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: segment {
    type: string
    sql: ${TABLE}."SEGMENT" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: sub_region {
    type: string
    sql: ${TABLE}."SUB_REGION" ;;
  }

  dimension: team_id {
    type: number
    sql: ${TABLE}."TEAM_ID" ;;
  }

  dimension: territory {
    type: string
    sql: ${TABLE}."TERRITORY" ;;
  }

##>>>>>>>>>>>>>>MEASURES<<<<<<<<<<<<<<<<<<
  ##REVENUES
  measure: crediting_revenue_in_usd {
    group_label: "Revenues"
    type: sum
    precision: 2
    value_format: "$###,###"
    sql: ${TABLE}."CREDITING_REVENUE_IN_USD" ;;
  }

  measure: revenue_in_usd {
    group_label: "Revenues"
    type: sum
    precision: 2
    value_format: "$###,###"
    sql: ${TABLE}."REVENUE_IN_USD" ;;
  }
  ##CONTRACTS total
  measure: total_active_contracts {
    group_label: "Contracts Active"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          then ${contract_id} end;;
  }

  measure: partner_eor_active_contracts {
    group_label: "Contracts Active"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'partner_eor'
          then ${contract_id} end;;
  }

  measure: affiliate_eor_active_contracts {
    group_label: "Contracts Active"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'affiliate_eor'
          then ${contract_id} end;;
  }

  measure: deel_eor_active_contracts {
    group_label: "Contracts Active"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'deel_eor'
          then ${contract_id} end;;
  }

  measure: free_eor_active_contracts {
    group_label: "Contracts Active"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'free_eor'
          then ${contract_id} end;;
  }

  measure: contractor_active_contracts {
    group_label: "Contracts Active"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'contractor'
          then ${contract_id} end;;
  }

  measure: shield_active_contracts {
    group_label: "Contracts Active"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'shield'
          then ${contract_id} end;;
  }

##CONTRACTS MTD
  measure: total_active_contracts_mtd {
    group_label: "Contracts Active - MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
        and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${contract_id} end;;
  }

  measure: partner_eor_active_contracts_mtd {
    group_label: "Contracts Active - MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'partner_eor'
          and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${contract_id} end;;
  }

  measure: affiliate_eor_active_contracts_mtd {
    group_label: "Contracts Active - MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'affiliate_eor'
          and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${contract_id} end;;
  }

  measure: deel_eor_active_contracts_mtd {
    group_label: "Contracts Active - MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'deel_eor'
          and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${contract_id} end;;
  }

  measure: free_eor_active_contracts_mtd {
    group_label: "Contracts Active - MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'free_eor'
          and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${contract_id} end;;
  }

  measure: contractor_active_contracts_mtd {
    group_label: "Contracts Active - MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'contractor'
          and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${contract_id} end;;
  }

  measure: shield_active_contracts_mtd {
    group_label: "Contracts Active - MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'shield'
          and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${contract_id} end;;
  }

##CONTRACTS NEW total
  measure: new_total_active_contracts {
    group_label: "Contracts Active - New"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
        and ${TABLE}."IS_NEW_CONTRACT" = True
          then ${contract_id} end;;
  }

  measure: new_partner_eor_active_contracts {
    group_label: "Contracts Active - New"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'partner_eor'
          and ${TABLE}."IS_NEW_CONTRACT" = True
          then ${contract_id} end;;
  }

  measure: new_affiliate_eor_active_contracts {
    group_label: "Contracts Active - New"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'affiliate_eor'
          and ${TABLE}."IS_NEW_CONTRACT" = True
          then ${contract_id} end;;
  }

  measure: new_deel_eor_active_contracts {
    group_label: "Contracts Active - New"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'deel_eor'
          and ${TABLE}."IS_NEW_CONTRACT" = True
          then ${contract_id} end;;
  }

  measure: new_free_eor_active_contracts {
    group_label: "Contracts Active - New"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'free_eor'
          and ${TABLE}."IS_NEW_CONTRACT" = True
          then ${contract_id} end;;
  }

  measure: new_contractor_active_contracts {
    group_label: "Contracts Active - New"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'contractor'
          and ${TABLE}."IS_NEW_CONTRACT" = True
          then ${contract_id} end;;
  }

  measure: new_shield_active_contracts {
    group_label: "Contracts Active - New"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'shield'
          and ${TABLE}."IS_NEW_CONTRACT" = True
          then ${contract_id} end;;
  }

##CONTRACTS NEW MTD
  measure: new_total_active_contracts_mtd {
    group_label: "Contracts Active - New MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
        and ${TABLE}."IS_NEW_CONTRACT" = True
        and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${contract_id} end;;
  }

  measure: new_partner_eor_active_contracts_mtd {
    group_label: "Contracts Active - New MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'partner_eor'
          and ${TABLE}."IS_NEW_CONTRACT" = True
          and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${contract_id} end;;
  }

  measure: new_affiliate_eor_active_contracts_mtd {
    group_label: "Contracts Active - New MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'affiliate_eor'
          and ${TABLE}."IS_NEW_CONTRACT" = True
          and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${contract_id} end;;
  }

  measure: new_deel_eor_active_contracts_mtd {
    group_label: "Contracts Active - New MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'deel_eor'
          and ${TABLE}."IS_NEW_CONTRACT" = True
          and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${contract_id} end;;
  }

  measure: new_free_eor_active_contracts_mtd {
    group_label: "Contracts Active - New MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'free_eor'
          and ${TABLE}."IS_NEW_CONTRACT" = True
          and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${contract_id} end;;
  }

  measure: new_contractor_active_contracts_mtd {
    group_label: "Contracts Active - New MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'contractor'
          and ${TABLE}."IS_NEW_CONTRACT" = True
          and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${contract_id} end;;
  }

  measure: new_shield_active_contracts_mtd {
    group_label: "Contracts Active - New MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          and ${contract_category} = 'shield'
          and ${TABLE}."IS_NEW_CONTRACT" = True
          and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${contract_id} end;;
  }
  ##CONTRACTS credited
  measure: total_credited_contracts {
    group_label: "Contracts Credited"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."CREDITING_REVENUE_IN_USD" > 0
          then ${contract_id} end;;
  }

  measure: partner_eor_credited_contracts {
    group_label: "Contracts Credited"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."CREDITING_REVENUE_IN_USD" > 0
          and ${contract_category} = 'partner_eor'
          then ${contract_id} end;;
  }

  measure: affiliate_eor_credited_contracts {
    group_label: "Contracts Credited"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."CREDITING_REVENUE_IN_USD" > 0
          and ${contract_category} = 'affiliate_eor'
          then ${contract_id} end;;
  }

  measure: deel_eor_credited_contracts {
    group_label: "Contracts Credited"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."CREDITING_REVENUE_IN_USD" > 0
          and ${contract_category} = 'deel_eor'
          then ${contract_id} end;;
  }

  measure: free_eor_credited_contracts {
    group_label: "Contracts Credited"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."CREDITING_REVENUE_IN_USD" > 0
          and ${contract_category} = 'free_eor'
          then ${contract_id} end;;
  }

  measure: contractor_credited_contracts {
    group_label: "Contracts Credited"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."CREDITING_REVENUE_IN_USD" > 0
          and ${contract_category} = 'contractor'
          then ${contract_id} end;;
  }

  measure: shield_credited_contracts {
    group_label: "Contracts Credited"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."CREDITING_REVENUE_IN_USD" > 0
          and ${contract_category} = 'shield'
          then ${contract_id} end;;
  }

##CONTRACTS CREDITED MTD
  measure: total_credited_contracts_mtd {
    group_label: "Contracts Credited - MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."CREDITING_REVENUE_IN_USD" > 0
        and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${contract_id} end;;
  }

  measure: partner_eor_credited_contracts_mtd {
    group_label: "Contracts Credited - MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."CREDITING_REVENUE_IN_USD" > 0
          and ${contract_category} = 'partner_eor'
          and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${contract_id} end;;
  }

  measure: affiliate_eor_credited_contracts_mtd {
    group_label: "Contracts Credited - MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."CREDITING_REVENUE_IN_USD" > 0
          and ${contract_category} = 'affiliate_eor'
          and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${contract_id} end;;
  }

  measure: deel_eor_credited_contracts_mtd {
    group_label: "Contracts Credited - MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."CREDITING_REVENUE_IN_USD" > 0
          and ${contract_category} = 'deel_eor'
          and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${contract_id} end;;
  }

  measure: free_eor_credited_contracts_mtd {
    group_label: "Contracts Credited - MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."CREDITING_REVENUE_IN_USD" > 0
          and ${contract_category} = 'free_eor'
          and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${contract_id} end;;
  }

  measure: contractor_credited_contracts_mtd {
    group_label: "Contracts Credited - MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."CREDITING_REVENUE_IN_USD" > 0
          and ${contract_category} = 'contractor'
          and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${contract_id} end;;
  }

  measure: shield_credited_contracts_mtd {
    group_label: "Contracts Credited - MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."CREDITING_REVENUE_IN_USD" > 0
          and ${contract_category} = 'shield'
          and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${contract_id} end;;
  }
  ###

  ## CLIENTS total
  measure: total_active_organizations {
    group_label: "Organizations Active"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
          then ${organization_id} end;;
  }

## CLIENTS MTD
  measure: total_active_organizations_mtd {
    group_label: "Organizations Active - MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
        and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${organization_id} end;;
  }

## CLIENTS NEW
  measure: new_total_active_organizations {
    group_label: "Organizations Active - New"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
        and ${TABLE}."IS_NEW_COMPANY_1MTH" = True
          then ${organization_id} end;;
  }

## CLIENTS MTD
  measure: new_total_active_organizations_mtd {
    group_label: "Organizations Active - New MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."REV_EOR_ADJUSTED" > 0
        and ${TABLE}."IS_NEW_COMPANY_1MTH" = True
        and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${organization_id} end;;
  }

}
