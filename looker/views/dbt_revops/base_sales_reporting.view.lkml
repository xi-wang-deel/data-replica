view: base_sales_reporting {
  sql_table_name: "DBT_REVOPS"."BASE_SALES_REPORTING"
    ;;

#######
  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: team_id {
    type: number
    sql: ${TABLE}."TEAM_ID" ;;
  }

  dimension: eor_team_id {
    type: number
    sql: ${TABLE}."EOR_TEAM_ID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension: account_name {
    type: string
    sql: ${TABLE}."ACCOUNT_NAME" ;;
  }

  dimension: company_name {
    type: string
    sql: ${TABLE}."COMPANY_NAME" ;;
  }

  dimension: legal_company_name_clean {
    type: string
    sql: ${TABLE}."LEGAL_COMPANY_NAME_CLEAN" ;;
  }

  dimension: admin_dash_link {
    type: string
    sql: ${TABLE}."ADMIN_DASH_LINK" ;;
  }

  dimension: contract_category {
    type: string
    sql: ${TABLE}."CONTRACT_CATEGORY" ;;
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE" ;;
  }

  dimension: is_deel_shield {
    type: yesno
    sql: ${TABLE}."IS_DEEL_SHIELD" ;;
  }

  dimension: total_price_per_month {
    type: number
    sql: ${TABLE}."TOTAL_PRICE_PER_MONTH" ;;
  }

  dimension: amount_flat {
    type: number
    sql: ${TABLE}."AMOUNT_FLAT" ;;
  }

  dimension: amount_free {
    type: number
    sql: ${TABLE}."AMOUNT_FREE" ;;
  }

  dimension: amount_per_contract {
    type: number
    sql: ${TABLE}."AMOUNT_PER_CONTRACT" ;;
  }

  dimension: amount_per_equipment {
    type: number
    sql: ${TABLE}."AMOUNT_PER_EQUIPMENT" ;;
  }

  dimension_group: effective_date {
    type: time
    sql: ${TABLE}."EFFECTIVE_DATE" ;;
  }

  dimension_group: exclusivity_end {
    type: time
    sql: ${TABLE}."EXCLUSIVITY_END" ;;
  }

  dimension_group: first_deposit_paid_at {
    type: time
    sql: ${TABLE}."FIRST_DEPOSIT_PAID_AT" ;;
  }

  dimension: contract_disp {
    type: string
    sql: ${TABLE}."CONTRACT_DISP" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: current_org_owner_id {
    type: string
    sql: ${TABLE}."CURRENT_ORG_OWNER_ID" ;;
  }

  dimension: current_org_owner_name {
    type: string
    sql: ${TABLE}."CURRENT_ORG_OWNER_NAME" ;;
  }

  dimension: contract_owner_id {
    type: string
    sql: ${TABLE}."CONTRACT_OWNER_ID" ;;
  }

  dimension: contract_owner_name {
    type: string
    sql: ${TABLE}."CONTRACT_OWNER_NAME" ;;
  }

  dimension: region {
    type: string
    sql: ${TABLE}."REGION" ;;
  }

  dimension: sub_region {
    type: string
    sql: ${TABLE}."SUB_REGION" ;;
  }

  dimension: territory {
    type: string
    sql: ${TABLE}."TERRITORY" ;;
  }

  dimension: segment {
    type: string
    sql: ${TABLE}."SEGMENT" ;;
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


  dimension_group: invoice_date {
    type: time
    sql: ${TABLE}."INVOICE_DATE" ;;
  }

  dimension: invoice_id {
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: revenue_stream_id {
    type: number
    sql: ${TABLE}."REVENUE_STREAM_ID" ;;
  }

  dimension: revenue_category {
    type: string
    sql: ${TABLE}."REVENUE_CATEGORY" ;;
  }

  dimension: revenue_stream {
    type: string
    sql: ${TABLE}."REVENUE_STREAM" ;;
  }

  dimension: grid_breakdown {
    type: string
    sql: ${TABLE}."GRID_BREAKDOWN" ;;
  }

  dimension: payment_rank {
    type: number
    sql: ${TABLE}."PAYMENT_RANK" ;;
  }

  dimension: crediting_window_start_dt {
    type: date
    sql: ${TABLE}."CREDITING_WINDOW_START_DT" ;;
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

  dimension: credit_report_date {
    type: date
    sql: ${TABLE}."CREDIT_REPORT_DATE" ;;
  }

  dimension: multiplier {
    type: number
    sql: ${TABLE}."MULTIPLIER" ;;
  }
#######

##>>>>>>>>>>>>>>MEASURES<<<<<<<<<<<<<<<<<<
  ##REVENUES
  measure: credited_revenue {
    group_label: "Revenues"
    type: sum
    precision: 2
    value_format: "$###,###"
    sql: ${TABLE}."CREDITED_REVENUE" ;;
  }

  measure: revenue_in_usd {
    group_label: "Revenues"
    type: sum
    precision: 2
    value_format: "$###,###"
    sql: ${TABLE}."REVENUE_IN_USD" ;;
  }
  ##CONTRACTS total
#   measure: total_active_contracts {
#     group_label: "Contracts Active"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           then ${contract_id} end;;
#   }

#   measure: partner_eor_active_contracts {
#     group_label: "Contracts Active"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'partner_eor'
#           then ${contract_id} end;;
#   }

#   measure: affiliate_eor_active_contracts {
#     group_label: "Contracts Active"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'affiliate_eor'
#           then ${contract_id} end;;
#   }

#   measure: deel_eor_active_contracts {
#     group_label: "Contracts Active"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'deel_eor'
#           then ${contract_id} end;;
#   }

#   measure: free_eor_active_contracts {
#     group_label: "Contracts Active"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'free_eor'
#           then ${contract_id} end;;
#   }

#   measure: contractor_active_contracts {
#     group_label: "Contracts Active"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'contractor'
#           then ${contract_id} end;;
#   }

#   measure: shield_active_contracts {
#     group_label: "Contracts Active"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'shield'
#           then ${contract_id} end;;
#   }

# ##CONTRACTS MTD
#   measure: total_active_contracts_mtd {
#     group_label: "Contracts Active - MTD"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#         and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
#           then ${contract_id} end;;
#   }

#   measure: partner_eor_active_contracts_mtd {
#     group_label: "Contracts Active - MTD"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'partner_eor'
#           and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
#           then ${contract_id} end;;
#   }

#   measure: affiliate_eor_active_contracts_mtd {
#     group_label: "Contracts Active - MTD"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'affiliate_eor'
#           and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
#           then ${contract_id} end;;
#   }

#   measure: deel_eor_active_contracts_mtd {
#     group_label: "Contracts Active - MTD"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'deel_eor'
#           and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
#           then ${contract_id} end;;
#   }

#   measure: free_eor_active_contracts_mtd {
#     group_label: "Contracts Active - MTD"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'free_eor'
#           and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
#           then ${contract_id} end;;
#   }

#   measure: contractor_active_contracts_mtd {
#     group_label: "Contracts Active - MTD"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'contractor'
#           and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
#           then ${contract_id} end;;
#   }

#   measure: shield_active_contracts_mtd {
#     group_label: "Contracts Active - MTD"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'shield'
#           and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
#           then ${contract_id} end;;
#   }

# ##CONTRACTS NEW total
#   measure: new_total_active_contracts {
#     group_label: "Contracts Active - New"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#         and ${TABLE}."IS_NEW_CONTRACT" = True
#           then ${contract_id} end;;
#   }

#   measure: new_partner_eor_active_contracts {
#     group_label: "Contracts Active - New"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'partner_eor'
#           and ${TABLE}."IS_NEW_CONTRACT" = True
#           then ${contract_id} end;;
#   }

#   measure: new_affiliate_eor_active_contracts {
#     group_label: "Contracts Active - New"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'affiliate_eor'
#           and ${TABLE}."IS_NEW_CONTRACT" = True
#           then ${contract_id} end;;
#   }

#   measure: new_deel_eor_active_contracts {
#     group_label: "Contracts Active - New"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'deel_eor'
#           and ${TABLE}."IS_NEW_CONTRACT" = True
#           then ${contract_id} end;;
#   }

#   measure: new_free_eor_active_contracts {
#     group_label: "Contracts Active - New"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'free_eor'
#           and ${TABLE}."IS_NEW_CONTRACT" = True
#           then ${contract_id} end;;
#   }

#   measure: new_contractor_active_contracts {
#     group_label: "Contracts Active - New"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'contractor'
#           and ${TABLE}."IS_NEW_CONTRACT" = True
#           then ${contract_id} end;;
#   }

#   measure: new_shield_active_contracts {
#     group_label: "Contracts Active - New"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'shield'
#           and ${TABLE}."IS_NEW_CONTRACT" = True
#           then ${contract_id} end;;
#   }

# ##CONTRACTS NEW MTD
#   measure: new_total_active_contracts_mtd {
#     group_label: "Contracts Active - New MTD"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#         and ${TABLE}."IS_NEW_CONTRACT" = True
#         and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
#           then ${contract_id} end;;
#   }

#   measure: new_partner_eor_active_contracts_mtd {
#     group_label: "Contracts Active - New MTD"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'partner_eor'
#           and ${TABLE}."IS_NEW_CONTRACT" = True
#           and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
#           then ${contract_id} end;;
#   }

#   measure: new_affiliate_eor_active_contracts_mtd {
#     group_label: "Contracts Active - New MTD"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'affiliate_eor'
#           and ${TABLE}."IS_NEW_CONTRACT" = True
#           and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
#           then ${contract_id} end;;
#   }

#   measure: new_deel_eor_active_contracts_mtd {
#     group_label: "Contracts Active - New MTD"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'deel_eor'
#           and ${TABLE}."IS_NEW_CONTRACT" = True
#           and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
#           then ${contract_id} end;;
#   }

#   measure: new_free_eor_active_contracts_mtd {
#     group_label: "Contracts Active - New MTD"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'free_eor'
#           and ${TABLE}."IS_NEW_CONTRACT" = True
#           and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
#           then ${contract_id} end;;
#   }

#   measure: new_contractor_active_contracts_mtd {
#     group_label: "Contracts Active - New MTD"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'contractor'
#           and ${TABLE}."IS_NEW_CONTRACT" = True
#           and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
#           then ${contract_id} end;;
#   }

#   measure: new_shield_active_contracts_mtd {
#     group_label: "Contracts Active - New MTD"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           and ${contract_category} = 'shield'
#           and ${TABLE}."IS_NEW_CONTRACT" = True
#           and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
#           then ${contract_id} end;;
# }
  ##CONTRACTS credited
  measure: total_credited_contracts {
    group_label: "Contracts Credited"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."CREDITED_REVENUE"> 0
          then ${contract_id} end;;
  }

  measure: partner_eor_credited_contracts {
    group_label: "Contracts Credited"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."CREDITED_REVENUE" > 0
          and ${contract_category} = 'partner_eor'
          then ${contract_id} end;;
  }

  measure: affiliate_eor_credited_contracts {
    group_label: "Contracts Credited"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."CREDITED_REVENUE" > 0
          and ${contract_category} = 'affiliate_eor'
          then ${contract_id} end;;
  }

  measure: deel_eor_credited_contracts {
    group_label: "Contracts Credited"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."CREDITED_REVENUE" > 0
          and ${contract_category} = 'deel_eor'
          then ${contract_id} end;;
  }

  measure: free_eor_credited_contracts {
    group_label: "Contracts Credited"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."CREDITED_REVENUE" > 0
          and ${contract_category} = 'free_eor'
          then ${contract_id} end;;
  }

  measure: contractor_credited_contracts {
    group_label: "Contracts Credited"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."CREDITED_REVENUE" > 0
          and ${contract_category} = 'contractor'
          then ${contract_id} end;;
  }

  measure: shield_credited_contracts {
    group_label: "Contracts Credited"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."CREDITED_REVENUE" > 0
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
        when ${TABLE}."CREDITED_REVENUE" > 0
        and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${contract_id} end;;
  }

  measure: partner_eor_credited_contracts_mtd {
    group_label: "Contracts Credited - MTD"
    type: count_distinct
    precision: 2
    sql:
      case
        when ${TABLE}."CREDITED_REVENUE" > 0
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
        when ${TABLE}."CREDITED_REVENUE" > 0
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
        when ${TABLE}."CREDITED_REVENUE" > 0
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
        when ${TABLE}."CREDITED_REVENUE" > 0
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
        when ${TABLE}."CREDITED_REVENUE" > 0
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
        when ${TABLE}."CREDITED_REVENUE" > 0
          and ${contract_category} = 'shield'
          and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
          then ${contract_id} end;;
  }
  ###

  ## CLIENTS total
#   measure: total_active_organizations {
#     group_label: "Organizations Active"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#           then ${organization_id} end;;
#   }

# ## CLIENTS MTD
#   measure: total_active_organizations_mtd {
#     group_label: "Organizations Active - MTD"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#         and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
#           then ${organization_id} end;;
#   }

# ## CLIENTS NEW
#   measure: new_total_active_organizations {
#     group_label: "Organizations Active - New"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#         and ${TABLE}."IS_NEW_COMPANY_1MTH" = True
#           then ${organization_id} end;;
#   }

# ## CLIENTS MTD
#   measure: new_total_active_organizations_mtd {
#     group_label: "Organizations Active - New MTD"
#     type: count_distinct
#     precision: 2
#     sql:
#       case
#         when ${TABLE}."REV_EOR_ADJUSTED" > 0
#         and ${TABLE}."IS_NEW_COMPANY_1MTH" = True
#         and date_part('day', current_timestamp) >= date_part('day', ${sales_revenue_raw})
#           then ${organization_id} end;;
#   }

}
