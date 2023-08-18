view: fact_organization_activity {
  sql_table_name: "DBT_SALES"."FACT_ORGANIZATION_ACTIVITY"
    ;;

###############<<<<<<<<<<<DIMENSIONS>>>>>>>>>>###############

  dimension: primary_key {
    primary_key: yes
    hidden:  yes
    sql: CONCAT(${TABLE}."DATE", ${TABLE}."ORGANIZATION_ID") ;;
  }

  dimension: h_contractor_contracts_payable {
    type: number
    hidden:  yes
    sql: ${TABLE}."CONTRACTOR_CONTRACTS_PAYABLE" ;;
  }

  dimension: ever_had_eor_contracts_payable {
    type: yesno
    sql: ${TABLE}."EVER_HAD_EOR_CONTRACTS_PAYABLE" ;;
  }

  dimension: ever_had_contractor_contracts_payable {
    type: yesno
    sql: ${TABLE}."EVER_HAD_CONTRACTOR_CONTRACTS_PAYABLE" ;;
  }

  dimension: new_or_existing_company {
    type: string
    sql: ${TABLE}."NEW_OR_EXISTING_COMPANY" ;;
  }

  dimension: h_new_contractor_contracts_payable {
    type: number
    hidden:  yes
    sql: ${TABLE}."NEW_CONTRACTOR_CONTRACTS_PAYABLE" ;;
  }


  dimension: h_contractor_revenue {
    type: number
    hidden:  yes
    sql: ${TABLE}."CONTRACTOR_REVENUE" ;;
  }

  dimension: h_contractor_revenue_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."CONTRACTOR_REVENUE_MTD" ;;
  }

  dimension_group: activity {
    type: time
    timeframes: [
      month,
      quarter
      #,year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."DATE" ;;
  }

  dimension: h_dpa_revenue {
    type: number
    hidden:  yes
    sql: ${TABLE}."DPA_REVENUE" ;;
  }

  dimension: h_dpa_revenue_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."DPA_REVENUE_MTD" ;;
  }

  dimension: h_eor_contracts_payable {
    type: number
    hidden:  yes
    sql: ${TABLE}."TOTAL_EOR_CONTRACTS_PAYABLE" ;;
  }

  dimension: h_deel_eor_contracts_payable {
    type: number
    hidden:  yes
    sql: ${TABLE}."DEEL_EOR_CONTRACTS_PAYABLE" ;;
  }

  dimension: h_partner_eor_contracts_payable {
    type: number
    hidden:  yes
    sql: ${TABLE}."PARTNER_EOR_CONTRACTS_PAYABLE" ;;
  }

  dimension: h_affiliate_eor_contracts_payable {
    type: number
    hidden:  yes
    sql: ${TABLE}."AFFILIATE_EOR_CONTRACTS_PAYABLE" ;;
  }

  dimension: h_free_eor_contracts_payable {
    type: number
    hidden:  yes
    sql: ${TABLE}."FREE_EOR_CONTRACTS_PAYABLE" ;;
  }

  dimension: h_new_eor_contracts_payable {
    type: number
    hidden:  yes
    sql: ${TABLE}."NEW_TOTAL_EOR_CONTRACTS_PAYABLE" ;;
  }

  dimension: h_new_deel_eor_contracts_payable {
    type: number
    hidden:  yes
    sql: ${TABLE}."NEW_DEEL_EOR_CONTRACTS_PAYABLE" ;;
  }

  dimension: h_new_partner_eor_contracts_payable {
    type: number
    hidden:  yes
    sql: ${TABLE}."NEW_PARTNER_EOR_CONTRACTS_PAYABLE" ;;
  }

  dimension: h_new_affiliate_eor_contracts_payable {
    type: number
    hidden:  yes
    sql: ${TABLE}."NEW_AFFILIATE_EOR_CONTRACTS_PAYABLE" ;;
  }

  dimension: h_new_free_eor_contracts_payable {
    type: number
    hidden:  yes
    sql: ${TABLE}."NEW_FREE_EOR_CONTRACTS_PAYABLE" ;;
  }

  dimension: h_eor_revenue {
    type: number
    hidden:  yes
    sql: ${TABLE}."EOR_REVENUE" ;;
  }

  dimension: h_eor_revenue_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."EOR_REVENUE_MTD" ;;
  }

  dimension: h_equipment_revenue {
    type: number
    hidden:  yes
    sql: ${TABLE}."EQUIPMENT_REVENUE" ;;
  }

  dimension: h_equipment_revenue_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."EQUIPMENT_REVENUE_MTD" ;;
  }

  dimension: h_fintech_revenue {
    type: number
    hidden:  yes
    sql: ${TABLE}."FINTECH_REVENUE" ;;
  }

  dimension: h_fintech_revenue_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."FINTECH_REVENUE_MTD" ;;
  }

  dimension: organization_id {
    type: number
    hidden:  yes
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: account_owner_id {
    type: number
    hidden:  yes
    sql: ${TABLE}."ACCOUNT_OWNER_ID" ;;
  }

  dimension: h_other_revenue {
    type: number
    hidden:  yes
    sql: ${TABLE}."OTHER_REVENUE" ;;
  }

  dimension: h_other_revenue_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."OTHER_REVENUE_MTD" ;;
  }

  dimension: h_shield_contracts_payable {
    type: number
    hidden:  yes
    sql: ${TABLE}."SHIELD_CONTRACTS_PAYABLE" ;;
  }

  dimension: h_new_shield_contracts_payable {
    type: number
    hidden:  yes
    sql: ${TABLE}."NEW_SHIELD_CONTRACTS_PAYABLE" ;;
  }

  dimension: h_shield_revenue {
    type: number
    hidden:  yes
    sql: ${TABLE}."SHIELD_REVENUE" ;;
  }

  dimension: h_shield_revenue_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."SHIELD_REVENUE_MTD" ;;
  }

  dimension: h_total_contracts_payable {
    type: number
    group_label: "Technical - Don't Use In Explore"
    label: "total_contracts_payable_for_org"
    sql: ${TABLE}."TOTAL_CONTRACTS_PAYABLE" ;;
  }

  dimension: h_new_total_contracts_payable {
    type: number
    hidden:  yes
    sql: ${TABLE}."NEW_TOTAL_CONTRACTS_PAYABLE" ;;
  }

  dimension: h_total_revenue {
    type: number
    hidden:  yes
    sql: ${TABLE}."TOTAL_REVENUE" ;;
  }

  dimension: h_total_revenue_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."TOTAL_REVENUE_MTD" ;;
  }

  dimension: Revenue_Types{
    group_label: "Technical - Don't Use In Explore"
    case: {
      when: {
        label: "Total Revenue"
        sql: 1=1 ;;
      }
      when: {
        label: "EOR Revenue"
        sql: 1=1 ;;
      }
      when: {
        label: "Contractor Revenue"
        sql: 1=1 ;;
      }
      when: {
        label: "FinTech Revenue"
        sql: 1=1 ;;
      }
      when: {
        label: "Shield Revenue"
        sql: 1=1 ;;
      }
      when: {
        label: "Equipment Revenue"
        sql: 1=1 ;;
      }
      when: {
        label: "DPA Revenue"
        sql: 1=1 ;;
      }
      when: {
        label: "Other Revenue"
        sql: 1=1 ;;
      }
    }
  }

  dimension: Contract_and_Client_Types{
    group_label: "Technical - Don't Use In Explore"
    case: {
      when: {
        label: "Total"
        sql: 1=1 ;;
      }
      when: {
        label: "EOR"
        sql: 1=1 ;;
      }
      when: {
        label: "Contractor"
        sql: 1=1 ;;
      }
      when: {
        label: "Shield"
        sql: 1=1 ;;
      }
    }
  }

  dimension: Contract_Types{
    group_label: "Technical - Don't Use In Explore"
    case: {
      when: {
        label: "Total"
        sql: 1=1 ;;
      }
      when: {
        label: "EOR - Total"
        sql: 1=1 ;;
      }
      when: {
        label: "EOR - Deel"
        sql: 1=1 ;;
      }
      when: {
        label: "EOR - Partner"
        sql: 1=1 ;;
      }
      when: {
        label: "EOR - Affiliate"
        sql: 1=1 ;;
      }
      when: {
        label: "EOR - Free"
        sql: 1=1 ;;
      }
      when: {
        label: "Contractor"
        sql: 1=1 ;;
      }
      when: {
        label: "Shield"
        sql: 1=1 ;;
      }
    }
  }

  ### MTD part for contracts
  dimension: h_total_contracts_payable_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."TOTAL_CONTRACTS_PAYABLE_MTD" ;;
  }

  dimension: h_total_eor_contracts_payable_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."TOTAL_EOR_CONTRACTS_PAYABLE_MTD" ;;
  }

  dimension: h_deel_eor_contracts_payable_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."DEEL_EOR_CONTRACTS_PAYABLE_MTD" ;;
  }

  dimension: h_partner_eor_contracts_payable_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."PARTNER_EOR_CONTRACTS_PAYABLE_MTD" ;;
  }

  dimension: h_affiliate_eor_contracts_payable_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."AFFILIATE_EOR_CONTRACTS_PAYABLE_MTD" ;;
  }

  dimension: h_free_eor_contracts_payable_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."FREE_EOR_CONTRACTS_PAYABLE_MTD" ;;
  }

  dimension: h_contractor_contracts_payable_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."CONTRACTOR_CONTRACTS_PAYABLE_MTD" ;;
  }

  dimension: h_shield_contracts_payable_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."SHIELD_CONTRACTS_PAYABLE_MTD" ;;
  }

  dimension: h_new_total_contracts_payable_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."NEW_TOTAL_CONTRACTS_PAYABLE_MTD" ;;
  }

  dimension: h_new_total_eor_contracts_payable_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."NEW_TOTAL_EOR_CONTRACTS_PAYABLE_MTD" ;;
  }

  dimension: h_new_deel_eor_contracts_payable_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."NEW_DEEL_EOR_CONTRACTS_PAYABLE_MTD" ;;
  }

  dimension: h_new_partner_eor_contracts_payable_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."NEW_PARTNER_EOR_CONTRACTS_PAYABLE_MTD" ;;
  }

  dimension: h_new_affiliate_eor_contracts_payable_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."NEW_AFFILIATE_EOR_CONTRACTS_PAYABLE_MTD" ;;
  }

  dimension: h_new_free_eor_contracts_payable_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."NEW_FREE_EOR_CONTRACTS_PAYABLE_MTD" ;;
  }

  dimension: h_new_contractor_contracts_payable_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."NEW_CONTRACTOR_CONTRACTS_PAYABLE_MTD" ;;
  }

  dimension: h_new_shield_contracts_payable_mtd {
    type: number
    hidden:  yes
    sql: ${TABLE}."NEW_SHIELD_CONTRACTS_PAYABLE_MTD" ;;
  }

  ########INVOICES

  dimension: count_total_invoices_paid_at {
    group_label: "Technical - Don't Use In Explore"
    type: number
    sql: ${TABLE}."COUNT_TOTAL_INVOICES_PAID_AT" ;;
  }

  dimension: count_contractor_invoices_paid_at {
    group_label: "Technical - Don't Use In Explore"
    type: number
    sql: ${TABLE}."COUNT_CONTRACTOR_INVOICES_PAID_AT" ;;
  }

  dimension: sum_contractor_invoices_paid_at_usd {
    type: number
    sql: ${TABLE}."SUM_CONTRACTOR_INVOICES_PAID_AT_USD" ;;
    hidden: yes
  }

  dimension: count_contractor_fx_invoices_paid_at {
    type: number
    sql: ${TABLE}."COUNT_CONTRACTOR_FX_INVOICES_PAID_AT" ;;
    hidden: yes
  }

  dimension: sum_contractor_fx_invoices_paid_at_usd {
    type: number
    sql: ${TABLE}."SUM_CONTRACTOR_FX_INVOICES_PAID_AT_USD" ;;
    hidden: yes
  }

  dimension: count_deel_invoices_paid_at {
    type: number
    sql: ${TABLE}."COUNT_DEEL_INVOICES_PAID_AT" ;;
    hidden: yes
  }

  dimension: sum_deel_invoices_paid_at_usd {
    type: number
    sql: ${TABLE}."SUM_DEEL_INVOICES_PAID_AT_USD" ;;
    hidden: yes
  }

  dimension: count_deel_fx_invoices_paid_at {
    type: number
    sql: ${TABLE}."COUNT_DEEL_FX_INVOICES_PAID_AT" ;;
    hidden: yes
  }

  dimension: sum_deel_fx_invoices_paid_at_usd {
    type: number
    sql: ${TABLE}."SUM_DEEL_FX_INVOICES_PAID_AT_USD" ;;
    hidden: yes
  }

  dimension: count_mass_pay_invoices_paid_at {
    type: number
    sql: ${TABLE}."COUNT_MASS_PAY_INVOICES_PAID_AT" ;;
    hidden: yes
  }

  dimension: sum_mass_pay_invoices_paid_at_usd {
    type: number
    sql: ${TABLE}."SUM_MASS_PAY_INVOICES_PAID_AT_USD" ;;
    hidden: yes
  }

  dimension: count_mass_pay_fx_invoices_paid_at {
    type: number
    sql: ${TABLE}."COUNT_MASS_PAY_FX_INVOICES_PAID_AT" ;;
    hidden: yes
  }

  dimension: sum_mass_pay_fx_invoices_paid_at_usd {
    type: number
    sql: ${TABLE}."SUM_MASS_PAY_FX_INVOICES_PAID_AT_USD" ;;
    hidden: yes
  }

###############<<<<<<<<<<<MOBILITY DIMENSIONS>>>>>>>>>>###############
  dimension: d_total_contracts_w_work_visa_active {
    type: number
    hidden: yes
    sql: ${TABLE}."TOTAL_CONTRACTS_W_WORK_VISA_ACTIVE" ;;
  }

  dimension: d_total_contracts_w_mob_mgmt_fee_subscription_active {
    type: number
    hidden: yes
    sql: ${TABLE}."TOTAL_CONTRACTS_W_MOB_MGMT_FEE_SUBSCRIPTION_ACTIVE" ;;
  }

  dimension: d_eor_contracts_w_work_visa_active {
    type: number
    hidden: yes
    sql: ${TABLE}."EOR_CONTRACTS_W_WORK_VISA_ACTIVE" ;;
  }

  dimension: d_eor_contracts_w_mob_mgmt_fee_subscription_active {
    type: number
    hidden: yes
    sql: ${TABLE}."EOR_CONTRACTS_W_MOB_MGMT_FEE_SUBSCRIPTION_ACTIVE" ;;
  }

###############<<<<<<<<<<<MEASURES>>>>>>>>>>###############
########REVENUE

  measure: total_revenue {
    type: sum
    group_label: "Revenue - Totals"
    precision: 2
    value_format: "$###,###"
    sql: ${h_total_revenue} ;;
    drill_fields: []
  }

  measure: ARR {
    type: sum
    group_label: "Revenue - Totals"
    precision: 2
    value_format: "$###,###"
    sql: ${h_total_revenue}*12 ;;
    drill_fields: []
  }

  measure: total_revenue_MTD {
    type: sum
    group_label: "Revenue - Totals MTD"
    precision: 2
    value_format: "$###,###"
    sql: ${h_total_revenue_mtd} ;;
    drill_fields: []
  }

  measure: fintech_revenue {
    type: sum
    group_label: "Revenue - Totals"
    precision: 2
    value_format: "$###,###"
    sql: ${h_fintech_revenue} ;;
    drill_fields: []
  }

  measure: fintech_revenue_MTD {
    type: sum
    group_label: "Revenue - Totals MTD"
    precision: 2
    value_format: "$###,###"
    sql: ${h_fintech_revenue_mtd} ;;
    drill_fields: []
  }

  measure: eor_revenue {
    type: sum
    group_label: "Revenue - Totals"
    precision: 2
    value_format: "$###,###"
    sql: ${h_eor_revenue} ;;
    drill_fields: []
  }

  measure: eor_revenue_MTD {
    type: sum
    group_label: "Revenue - Totals MTD"
    precision: 2
    value_format: "$###,###"
    sql: ${h_eor_revenue_mtd} ;;
    drill_fields: []
  }

  measure: contractor_revenue {
    type: sum
    group_label: "Revenue - Totals"
    precision: 2
    value_format: "$###,###"
    sql: ${h_contractor_revenue} ;;
    drill_fields: []
  }

  measure: contractor_revenue_MTD {
    type: sum
    group_label: "Revenue - Totals MTD"
    precision: 2
    value_format: "$###,###"
    sql: ${h_contractor_revenue_mtd} ;;
    drill_fields: []
  }

  measure: shield_revenue {
    type: sum
    group_label: "Revenue - Totals"
    precision: 2
    value_format: "$###,###"
    sql: ${h_shield_revenue} ;;
    drill_fields: []
  }

  measure: shield_revenue_MTD {
    type: sum
    group_label: "Revenue - Totals MTD"
    precision: 2
    value_format: "$###,###"
    sql: ${h_shield_revenue_mtd} ;;
    drill_fields: []
  }

  measure: equipment_revenue {
    type: sum
    group_label: "Revenue - Totals"
    precision: 2
    value_format: "$###,###"
    sql: ${h_equipment_revenue} ;;
    drill_fields: []
  }

  measure: equipment_revenue_MTD {
    type: sum
    group_label: "Revenue - Totals MTD"
    precision: 2
    value_format: "$###,###"
    sql: ${h_equipment_revenue_mtd} ;;
    drill_fields: []
  }

  measure: dpa_revenue {
    type: sum
    group_label: "Revenue - Totals"
    precision: 2
    value_format: "$###,###"
    sql: ${h_dpa_revenue} ;;
    drill_fields: []
  }

  measure: dpa_revenue_MTD {
    type: sum
    group_label: "Revenue - Totals MTD"
    precision: 2
    value_format: "$###,###"
    sql: ${h_dpa_revenue_mtd} ;;
    drill_fields: []
  }

  measure: other_revenue {
    type: sum
    group_label: "Revenue - Totals"
    precision: 2
    value_format: "$###,###"
    sql: ${h_other_revenue} ;;
    drill_fields: []
  }

  measure: other_revenue_MTD {
    type: sum
    group_label: "Revenue - Totals MTD"
    precision: 2
    value_format: "$###,###"
    sql: ${h_other_revenue_mtd} ;;
    drill_fields: []
  }

###############<<<<<<<<<<<MEASURES>>>>>>>>>>###############
########CONTRACTS PAYABLE

  measure: total_contracts_payable {
    type: sum
    group_label: "Contracts payable - Totals"
    sql: ${h_total_contracts_payable} ;;
    drill_fields: []
  }

  measure: pct_contracts_payable {
    label: "% total contracts payable"
    type: number
    value_format_name: percent_2
    group_label: "Contracts payable - Totals"
    sql: ${total_contracts_payable} / ${total_contracts_active} ;;
    drill_fields: []
  }

  measure: eor_contracts_payable {
    label: "Total Eor Contracts payable"
    type: sum
    group_label: "Contracts payable - Totals"
    sql: ${h_eor_contracts_payable} ;;
    drill_fields: []
  }

  measure: pct_eor_contracts_payable {
    label: "% eor contracts payable"
    type: number
    value_format_name: percent_2
    group_label: "Contracts payable - Totals"
    sql: ${eor_contracts_payable} / ${total_eor_contracts_active} ;;
    drill_fields: []
  }

  measure: deel_eor_contracts_payable {
    type: sum
    group_label: "Contracts payable - Totals"
    sql: ${h_deel_eor_contracts_payable} ;;
    drill_fields: []
  }

  measure: partner_eor_contracts_payable {
    type: sum
    group_label: "Contracts payable - Totals"
    sql: ${h_partner_eor_contracts_payable} ;;
    drill_fields: []
  }

  measure: affiliate_eor_contracts_payable {
    type: sum
    group_label: "Contracts payable - Totals"
    sql: ${h_affiliate_eor_contracts_payable} ;;
    drill_fields: []
  }

  measure: free_eor_contracts_payable {
    type: sum
    group_label: "Contracts payable - Totals"
    sql: ${h_free_eor_contracts_payable} ;;
    drill_fields: []
  }

  measure: contractor_contracts_payable {
    type: sum
    group_label: "Contracts payable - Totals"
    sql: ${h_contractor_contracts_payable} ;;
    drill_fields: []
  }

  measure: shield_contracts_payable {
    type: sum
    group_label: "Contracts payable - Totals"
    sql: ${h_shield_contracts_payable} ;;
    drill_fields: []
  }

  measure: new_total_contracts_payable {
    type: sum
    group_label: "Contracts payable - New"
    sql: ${h_new_total_contracts_payable} ;;
    drill_fields: []
  }

  measure: new_eor_contracts_payable {
    label: "New Total Eor Contracts Payable"
    type: sum
    group_label: "Contracts payable - New"
    sql: ${h_new_eor_contracts_payable} ;;
    drill_fields: []
  }

  measure: new_deel_eor_contracts_payable {
    type: sum
    group_label: "Contracts payable - New"
    sql: ${h_new_deel_eor_contracts_payable} ;;
    drill_fields: []
  }

  measure: new_partner_eor_contracts_payable {
    type: sum
    group_label: "Contracts payable - New"
    sql: ${h_new_partner_eor_contracts_payable} ;;
    drill_fields: []
  }

  measure: new_affiliate_eor_contracts_payable {
    type: sum
    group_label: "Contracts payable - New"
    sql: ${h_new_affiliate_eor_contracts_payable} ;;
    drill_fields: []
  }

  measure: new_free_eor_contracts_payable {
    type: sum
    group_label: "Contracts payable - New"
    sql: ${h_new_free_eor_contracts_payable} ;;
    drill_fields: []
  }


  measure: new_contractor_contracts_payable {
    type: sum
    group_label: "Contracts payable - New"
    sql: ${h_new_contractor_contracts_payable} ;;
    drill_fields: []
  }

  measure: new_shield_contracts_payable {
    type: sum
    group_label: "Contracts payable - New"
    sql: ${h_new_shield_contracts_payable} ;;
    drill_fields: []
  }

  measure: total_contracts_payable_mtd {
    type: sum
    group_label: "Contracts payable - Totals MTD"
    sql: ${h_total_contracts_payable_mtd} ;;
    drill_fields: []
  }

  measure: total_eor_contracts_payable_mtd {
    type: sum
    group_label: "Contracts payable - Totals MTD"
    sql: ${h_total_eor_contracts_payable_mtd} ;;
    drill_fields: []
  }

  measure: deel_eor_contracts_payable_mtd {
    type: sum
    group_label: "Contracts payable - Totals MTD"
    sql: ${h_deel_eor_contracts_payable_mtd} ;;
    drill_fields: []
  }

  measure: partner_eor_contracts_payable_mtd {
    type: sum
    group_label: "Contracts payable - Totals MTD"
    sql: ${h_partner_eor_contracts_payable_mtd} ;;
    drill_fields: []
  }

  measure: affiliate_eor_contracts_payable_mtd {
    type: sum
    group_label: "Contracts payable - Totals MTD"
    sql: ${h_affiliate_eor_contracts_payable_mtd} ;;
    drill_fields: []
  }

  measure: free_eor_contracts_payable_mtd {
    type: sum
    group_label: "Contracts payable - Totals MTD"
    sql: ${h_free_eor_contracts_payable_mtd} ;;
    drill_fields: []
  }

  measure: contractor_contracts_payable_mtd {
    type: sum
    group_label: "Contracts payable - Totals MTD"
    sql: ${h_contractor_contracts_payable_mtd} ;;
    drill_fields: []
  }

  measure: shield_contracts_payable_mtd {
    type: sum
    group_label: "Contracts payable - Totals MTD"
    sql: ${h_shield_contracts_payable_mtd} ;;
    drill_fields: []
  }

  measure: new_total_contracts_payable_mtd {
    type: sum
    group_label: "Contracts payable - New MTD"
    sql: ${h_new_total_contracts_payable_mtd} ;;
    drill_fields: []
  }

  measure: new_total_eor_contracts_payable_mtd {
    type: sum
    group_label: "Contracts payable - New MTD"
    sql: ${h_new_total_eor_contracts_payable_mtd} ;;
    drill_fields: []
  }

  measure: new_deel_eor_contracts_payable_mtd {
    type: sum
    group_label: "Contracts payable - New MTD"
    sql: ${h_new_deel_eor_contracts_payable_mtd} ;;
    drill_fields: []
  }

  measure: new_partner_eor_contracts_payable_mtd {
    type: sum
    group_label: "Contracts payable - New MTD"
    sql: ${h_new_partner_eor_contracts_payable_mtd} ;;
    drill_fields: []
  }

  measure: new_affiliate_eor_contracts_payable_mtd {
    type: sum
    group_label: "Contracts payable - New MTD"
    sql: ${h_new_affiliate_eor_contracts_payable_mtd} ;;
    drill_fields: []
  }

  measure: new_free_eor_contracts_payable_mtd {
    type: sum
    group_label: "Contracts payable - New MTD"
    sql: ${h_new_free_eor_contracts_payable_mtd} ;;
    drill_fields: []
  }


  measure: new_contractor_contracts_payable_mtd {
    type: sum
    group_label: "Contracts payable - New MTD"
    sql: ${h_new_contractor_contracts_payable_mtd} ;;
    drill_fields: []
  }

  measure: new_shield_contracts_payable_mtd {
    type: sum
    group_label: "Contracts payable - New MTD"
    sql: ${h_new_shield_contracts_payable_mtd} ;;
    drill_fields: []
  }

## ACTIVE CONTRACTS

  dimension: h_total_contracts_active {
    type: number
    hidden: yes
    sql: ${TABLE}."TOTAL_CONTRACTS_ACTIVE" ;;
  }

  measure: total_contracts_active {
    type: sum
    group_label: "Contracts active"
    sql: ${h_total_contracts_active} ;;
    drill_fields: []
  }

  measure: total_contracts_w_work_visa_active {
    type: sum
    group_label: "Contracts active"
    sql: ${d_total_contracts_w_work_visa_active} ;;
    drill_fields: []
  }

  measure: total_contracts_w_mob_mgmt_fee_subscription_active {
    type: sum
    group_label: "Contracts active"
    sql: ${d_total_contracts_w_mob_mgmt_fee_subscription_active} ;;
    drill_fields: []
  }

  dimension: h_total_eor_contracts_active {
    type: number
    hidden: yes
    sql: ${TABLE}."TOTAL_EOR_CONTRACTS_ACTIVE" ;;
  }

  measure: total_eor_contracts_active {
    type: sum
    group_label: "Contracts active"
    sql: ${h_total_eor_contracts_active} ;;
    drill_fields: []
  }

  measure: eor_contracts_w_work_visa_active {
    type: sum
    group_label: "Contracts active"
    sql: ${d_eor_contracts_w_work_visa_active} ;;
    drill_fields: []
  }

  measure: eor_contracts_w_mob_mgmt_fee_subscription_active {
    type: sum
    group_label: "Contracts active"
    sql: ${d_eor_contracts_w_mob_mgmt_fee_subscription_active} ;;
    drill_fields: []
  }

  dimension: h_deel_eor_contracts_active {
    type: number
    hidden: yes
    sql: ${TABLE}."DEEL_EOR_CONTRACTS_ACTIVE" ;;
  }

  measure: deel_eor_contracts_active {
    type: sum
    group_label: "Contracts active"
    sql: ${h_deel_eor_contracts_active} ;;
    drill_fields: []
  }

  dimension: h_partner_eor_contracts_active {
    type: number
    hidden: yes
    sql: ${TABLE}."PARTNER_EOR_CONTRACTS_ACTIVE" ;;
  }

  measure: partner_eor_contracts_active {
    type: sum
    group_label: "Contracts active"
    sql: ${h_partner_eor_contracts_active} ;;
    drill_fields: []
  }

  dimension: h_affiliate_eor_contracts_active {
    type: number
    hidden: yes
    sql: ${TABLE}."AFFILIATE_EOR_CONTRACTS_ACTIVE" ;;
  }

  measure: affiliate_eor_contracts_active {
    type: sum
    group_label: "Contracts active"
    sql: ${h_affiliate_eor_contracts_active} ;;
    drill_fields: []
  }

  dimension: h_free_eor_contracts_active {
    type: number
    hidden: yes
    sql: ${TABLE}."FREE_EOR_CONTRACTS_ACTIVE" ;;
  }

  measure: free_eor_contracts_active {
    type: sum
    group_label: "Contracts active"
    sql: ${h_free_eor_contracts_active} ;;
    drill_fields: []
  }

  dimension: h_contractor_contracts_active {
    type: number
    hidden: yes
    sql: ${TABLE}."CONTRACTOR_CONTRACTS_ACTIVE" ;;
  }

  measure: contractor_contracts_active {
    type: sum
    group_label: "Contracts active"
    sql: ${h_contractor_contracts_active} ;;
    drill_fields: []
  }

  dimension: h_shield_msas_active {
    type: number
    hidden: yes
    sql: ${TABLE}."SHIELD_MSAS_ACTIVE" ;;
  }

  measure: shield_msas_active {
    type: sum
    group_label: "Contracts active"
    sql: ${h_shield_msas_active} ;;
    drill_fields: []
  }

  dimension: h_shield_contracts_active {
    type: number
    hidden: yes
    sql: ${TABLE}."SHIELD_CONTRACTS_ACTIVE" ;;
  }

  measure: shield_contracts_active {
    type: sum
    group_label: "Contracts active"
    sql: ${h_shield_contracts_active} ;;
    drill_fields: []
  }

###############<<<<<<<<<<<MEASURES>>>>>>>>>>###############
########ORGANIZATIONS PAYABLE
##TOTAL
  measure: total_orgs_payable {
    type: sum
    group_label: "Organizations payable - Totals"
    sql:
      CASE WHEN
                  ${h_total_contracts_payable} > 0
                  OR ${h_eor_contracts_payable} > 0
                  OR ${h_contractor_contracts_payable} > 0
                  OR ${h_shield_contracts_payable} >0
          THEN 1 ELSE 0 END ;;
    drill_fields: [invoices_detail*]
  }

  measure: pct_orgs_payable {
    label: "% orgs payable"
    type: number
    value_format_name: percent_2
    group_label: "Organizations payable - Totals"
    sql: ${total_orgs_payable} / ${total_orgs_active} ;;
    drill_fields: []
  }

  measure: eor_orgs_payable {
    type: sum
    group_label: "Organizations payable - Totals"
    sql:
      CASE WHEN
                  ${h_eor_contracts_payable} > 0
          THEN 1 ELSE 0 END ;;
    drill_fields: [invoices_detail*]
  }

  measure: contractor_orgs_payable {
    type: sum
    group_label: "Organizations payable - Totals"
    sql:
      CASE WHEN
                  ${h_contractor_contracts_payable} > 0
          THEN 1 ELSE 0 END ;;
    drill_fields: [invoices_detail*]
  }

  measure: shield_orgs_payable {
    type: sum
    group_label: "Organizations payable - Totals"
    sql:
      CASE WHEN
                  ${h_shield_contracts_payable} >0
          THEN 1 ELSE 0 END ;;
    drill_fields: [invoices_detail*]
  }

  ## ORGANIZATIONS WITH CONTRACTS ACTIVE
  measure: total_orgs_active {
    type: count_distinct
    group_label: "Organizations active - Totals"
    sql:
      CASE WHEN
                  ${h_total_contracts_active} > 0
                  OR ${h_total_eor_contracts_active} > 0
                  OR ${h_contractor_contracts_active} > 0
                  OR ${h_shield_contracts_active} >0
          THEN ${primary_key} ELSE null END ;;
    drill_fields: [invoices_detail*]
  }

  measure: total_distint_orgs_active {
    type: count_distinct
    group_label: "Organizations active - Totals"
    sql:
      CASE WHEN
                  ${h_total_contracts_active} > 0
                  OR ${h_total_eor_contracts_active} > 0
                  OR ${h_contractor_contracts_active} > 0
                  OR ${h_shield_contracts_active} >0
          THEN ${organization_id} ELSE null END ;;
    drill_fields: [invoices_detail*]
  }

  measure: eor_orgs_active {
    type: sum
    group_label: "Organizations active - Totals"
    sql:
      CASE WHEN
                  ${h_total_eor_contracts_active} > 0
          THEN 1 ELSE 0 END ;;
    drill_fields: [invoices_detail*]
  }

  measure: contractor_orgs_active {
    type: sum
    group_label: "Organizations active - Totals"
    sql:
      CASE WHEN
                  ${h_contractor_contracts_active} > 0
          THEN 1 ELSE 0 END ;;
    drill_fields: [invoices_detail*]
  }

  measure: shield_orgs_active {
    type: sum
    group_label: "Organizations active - Totals"
    sql:
      CASE WHEN
                  ${h_shield_contracts_active} >0
          THEN 1 ELSE 0 END ;;
    drill_fields: [invoices_detail*]
  }

  ##NEW
  measure: new_total_orgs_payable {
    type: sum
    group_label: "Organizations payable - New"
    sql:
      CASE WHEN
                  (${h_total_contracts_payable} > 0
                  OR ${h_eor_contracts_payable} > 0
                  OR ${h_contractor_contracts_payable} > 0
                  OR ${h_shield_contracts_payable} >0)
                  AND ${new_or_existing_company} = 'New_Company'
          THEN 1 ELSE 0 END ;;
    drill_fields: [invoices_detail*]
  }

  measure:new_eor_orgs_payable {
    type: sum
    group_label: "Organizations payable - New"
    sql:
      CASE WHEN
                  ${h_eor_contracts_payable} > 0
                  AND ${new_or_existing_company} = 'New_Company'
          THEN 1 ELSE 0 END ;;
    drill_fields: [invoices_detail*]
  }

  measure: new_contractor_orgs_payable {
    type: sum
    group_label: "Organizations payable - New"
    sql:
      CASE WHEN
                  ${h_contractor_contracts_payable} > 0
                  AND ${new_or_existing_company} = 'New_Company'
          THEN 1 ELSE 0 END ;;
    drill_fields: [invoices_detail*]
  }

  measure: new_shield_orgs_payable {
    type: sum
    group_label: "Organizations payable - New"
    sql:
      CASE WHEN
                  ${h_shield_contracts_payable} >0
                  AND ${new_or_existing_company} = 'New_Company'
          THEN 1 ELSE 0 END ;;
    drill_fields: [invoices_detail*]
  }
## TOTAL MTD
  measure: total_orgs_payable_mtd {
    type: sum
    group_label: "Organizations payable - Totals MTD"
    sql:
      CASE WHEN
                  ${h_total_contracts_payable_mtd} > 0
                  OR ${h_total_eor_contracts_payable_mtd} > 0
                  OR ${h_contractor_contracts_payable_mtd} > 0
                  OR ${h_shield_contracts_payable_mtd} >0
          THEN 1 ELSE 0 END ;;
    drill_fields: [invoices_detail*]
  }

  measure:eor_orgs_payable_mtd {
    type: sum
    group_label: "Organizations payable - Totals MTD"
    sql:
      CASE WHEN
                  ${h_total_eor_contracts_payable_mtd} > 0
          THEN 1 ELSE 0 END ;;
    drill_fields: [invoices_detail*]
  }

  measure: contractor_orgs_payable_mtd {
    type: sum
    group_label: "Organizations payable - Totals MTD"
    sql:
      CASE WHEN
                  ${h_contractor_contracts_payable_mtd} > 0
          THEN 1 ELSE 0 END ;;
    drill_fields: [invoices_detail*]
  }

  measure: shield_orgs_payable_mtd {
    type: sum
    group_label: "Organizations payable - Totals MTD"
    sql:
      CASE WHEN
                  ${h_shield_contracts_payable_mtd} >0
          THEN 1 ELSE 0 END ;;
    drill_fields: [invoices_detail*]
  }
  ##NEW MTD
  measure: new_total_orgs_payable_mtd {
    type: sum
    group_label: "Organizations payable - New MTD"
    sql:
      CASE WHEN
                  (${h_total_contracts_payable_mtd} > 0
                  OR ${h_total_eor_contracts_payable_mtd} > 0
                  OR ${h_contractor_contracts_payable_mtd} > 0
                  OR ${h_shield_contracts_payable_mtd} >0)
                  AND ${new_or_existing_company} = 'New_Company'
          THEN 1 ELSE 0 END ;;
    drill_fields: [invoices_detail*]
  }

  measure:new_eor_orgs_payable_mtd {
    type: sum
    group_label: "Organizations payable - New MTD"
    sql:
      CASE WHEN
                  ${h_total_eor_contracts_payable_mtd} > 0
                  AND ${new_or_existing_company} = 'New_Company'
          THEN 1 ELSE 0 END ;;
    drill_fields: [invoices_detail*]
  }

  measure: new_contractor_orgs_payable_mtd {
    type: sum
    group_label: "Organizations payable - New MTD"
    sql:
      CASE WHEN
                  ${h_contractor_contracts_payable_mtd} > 0
                  AND ${new_or_existing_company} = 'New_Company'
          THEN 1 ELSE 0 END ;;
    drill_fields: [invoices_detail*]
  }

  measure: new_shield_orgs_payable_mtd {
    type: sum
    group_label: "Organizations payable - New MTD"
    sql:
      CASE WHEN
                  ${h_shield_contracts_payable_mtd} >0
                  AND ${new_or_existing_company} = 'New_Company'
          THEN 1 ELSE 0 END ;;
    drill_fields: [invoices_detail*]
  }


###############<<<<<<<<<<<MEASURES>>>>>>>>>>###############
########CALCULATED

  measure: avg_revenue_per_org {
    type: number
    group_label: "Averages"
    value_format: "$###,###.00"
    sql: ${total_revenue}/NULLIF(${total_orgs_payable},0) ;;
    drill_fields: []
  }

  measure: avg_eor_revenue_per_org {
    type: number
    group_label: "Averages"
    value_format: "$###,###.00"
    sql: ${eor_revenue}/NULLIF(${eor_orgs_payable},0) ;;
    drill_fields: []
  }

  measure: avg_contractor_revenue_per_org {
    type: number
    group_label: "Averages"
    value_format: "$###,###.00"
    sql: ${contractor_revenue}/NULLIF(${contractor_orgs_payable},0) ;;
    drill_fields: []
  }

  measure: avg_shield_revenue_per_org {
    type: number
    group_label: "Averages"
    value_format: "$###,###.00"
    sql: ${shield_revenue}/NULLIF(${shield_orgs_payable},0) ;;
    drill_fields: []
  }

  measure: avg_revenue_per_contract {
    type: number
    group_label: "Averages"
    value_format: "$###,###.00"
    sql: ${total_revenue}/NULLIF(${total_contracts_payable},0) ;;
    drill_fields: []
  }

  measure: avg_eor_revenue_per_contract {
    type: number
    group_label: "Averages"
    value_format: "$###,###.00"
    sql: ${eor_revenue}/NULLIF(${eor_contracts_payable},0) ;;
    drill_fields: []
  }

  measure: avg_contractor_revenue_per_contract {
    type: number
    group_label: "Averages"
    value_format: "$###,###.00"
    sql: ${contractor_revenue}/NULLIF(${contractor_contracts_payable},0) ;;
    drill_fields: []
  }

  measure: avg_shield_revenue_per_contract {
    type: number
    group_label: "Averages"
    value_format: "$###,###.00"
    sql: ${shield_revenue}/NULLIF(${shield_contracts_payable},0) ;;
    drill_fields: []
  }

  measure: total_invoices_paid_at {
    type: sum
    group_label: "Invoices"
    value_format: "0"
    sql: ${count_total_invoices_paid_at} ;;
    drill_fields: [invoices_detail*]
  }

  measure: contractor_invoices_paid_at {
    type: sum
    group_label: "Invoices"
    precision: 2
    sql: ${count_contractor_invoices_paid_at} ;;
  }

  measure: contractor_invoices_paid_at_usd {
    type: sum
    group_label: "Invoices"
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_contractor_invoices_paid_at_usd} ;;
  }

  measure: contractor_fx_invoices_paid_at {
    type: sum
    group_label: "Invoices"
    precision: 2
    sql: ${count_contractor_fx_invoices_paid_at} ;;
  }

  measure: fx_invoices_paid_at_usd {
    type: sum
    group_label: "Invoices"
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_contractor_fx_invoices_paid_at_usd} ;;
  }

  measure: deel_invoices_paid_at {
    type: sum
    group_label: "Invoices"
    precision: 2
    sql: ${count_deel_invoices_paid_at} ;;
  }

  measure: deel_invoices_paid_at_usd {
    type: sum
    group_label: "Invoices"
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_deel_invoices_paid_at_usd} ;;
  }

  measure: deel_fx_invoices_paid_at {
    type: sum
    group_label: "Invoices"
    precision: 2
    sql: ${count_deel_fx_invoices_paid_at} ;;
  }

  measure: deel_fx_invoices_paid_at_usd {
    type: sum
    group_label: "Invoices"
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_deel_fx_invoices_paid_at_usd} ;;
  }

  measure: mass_pay_invoices_paid_at {
    type: sum
    group_label: "Invoices"
    precision: 2
    sql: ${count_mass_pay_invoices_paid_at} ;;
  }

  measure: mass_pay_invoices_paid_at_usd {
    type: sum
    group_label: "Invoices"
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_mass_pay_invoices_paid_at_usd} ;;
  }

  measure: mass_pay_fx_invoices_paid_at {
    type: sum
    group_label: "Invoices"
    precision: 2
    sql: ${count_mass_pay_fx_invoices_paid_at} ;;
  }

  measure: mass_pay_fx_invoices_paid_at_usd {
    type: sum
    group_label: "Invoices"
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_mass_pay_fx_invoices_paid_at_usd} ;;
  }

  set: invoices_detail {
    fields: [organization_id, organization.company_name ]
  }


}
