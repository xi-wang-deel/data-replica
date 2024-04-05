view: contractor_activity {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.fact_contractor_activity
    -- if prod -- analytics.dbt_postgres_rds.fact_contractor_activity
    ;;

  dimension_group: day {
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
    sql: ${TABLE}."DAY" ;;
  }

  dimension: contractor_id {
    type: number
    sql: ${TABLE}."CONTRACTOR_ID" ;;
  }

  dimension: is_month_last_day_or_now {
    type: number
    sql: ${TABLE}."IS_MONTH_LAST_DAY_OR_NOW" ;;
    description: "Use this flag if using '_active' fields to prevent duplication over periods greater than a day."
  }

  dimension: is_end_of_quarter_or_now {
    type: number
    sql: ${TABLE}."IS_END_OF_QUARTER_OR_NOW" ;;
    description: "Use this flag if using '_active' fields to prevent duplication over periods greater than a day."
  }

  dimension: count_total_contracts_active {
    type: number
    sql: ${TABLE}."COUNT_TOTAL_CONTRACTS_ACTIVE" ;;
    description: "Active contracts on a given day."
  }

  dimension: count_unique_contracts_active {
    type: number
    sql: ${TABLE}."COUNT_UNIQUE_CONTRACTS_ACTIVE" ;;
    description: "Active contracts on a given day deduplicated by contractor."
    hidden: yes
  }

  dimension: count_eor_contracts_active {
    type: number
    sql: ${TABLE}."COUNT_EOR_CONTRACTS_ACTIVE" ;;
    description: "Active EOR contracts on a given day."
    hidden: yes
  }

  dimension: count_milestone_contracts_active {
    type: number
    sql: ${TABLE}."COUNT_MILESTONE_CONTRACTS_ACTIVE" ;;
    description: "Active milestone contracts on a given day."
    hidden: yes
  }

  dimension: count_fixed_contracts_active {
    type: number
    sql: ${TABLE}."COUNT_FIXED_CONTRACTS_ACTIVE" ;;
    description: "Active fixed contracts on a given day."
    hidden: yes
  }

  dimension: count_payg_contracts_active {
    type: number
    sql: ${TABLE}."COUNT_PAYG_CONTRACTS_ACTIVE" ;;
    description: "Active payg contracts on a given day."
    hidden: yes
  }

  dimension: count_active_shielded_contracts {
    type: number
    sql: ${TABLE}."COUNT_ACTIVE_SHIELDED_CONTRACTS" ;;
    description: "Active Shielded contracts on a given day."
    hidden: yes
  }

  dimension: count_eor_contracts_effective {
    type: number
    sql: ${TABLE}."COUNT_EOR_CONTRACTS_EFFECTIVE" ;;
    description: "Active EOR contracts effective on a given day."
    hidden: yes
  }

  dimension: count_total_invoices_issued_at {
    type: number
    sql: ${TABLE}."COUNT_TOTAL_INVOICES_ISSUED_AT" ;;
  }

  dimension: count_total_invoices_issued_at_paid_processing {
    type: number
    sql: ${TABLE}."COUNT_TOTAL_INVOICES_ISSUED_AT_PAID_PROCESSING" ;;
  }

  dimension: sum_total_invoices_issued_at_usd_paid_processing {
    type: number
    sql: ${TABLE}."COUNT_TOTAL_INVOICES_ISSUED_AT_USD_PAID_PROCESSING" ;;
  }

  dimension: count_total_invoices_paid_at {
    type: number
    sql: ${TABLE}."COUNT_TOTAL_INVOICES_PAID_AT" ;;
  }

  dimension: count_contractor_invoices_paid_at {
    type: number
    sql: ${TABLE}."COUNT_CONTRACTOR_INVOICES_PAID_AT" ;;
    hidden: yes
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

  dimension: count_total_advances_active {
    type: number
    sql: ${TABLE}."COUNT_TOTAL_ADVANCES_ACTIVE" ;;
  }

  dimension: sum_total_advance_amount_active_usd {
    type: number
    sql: ${TABLE}."SUM_TOTAL_ADVANCE_AMOUNT_ACTIVE_USD" ;;
    hidden: yes
  }

  dimension: sum_total_advance_revenue_active_usd {
    type: number
    sql: ${TABLE}."SUM_TOTAL_ADVANCE_REVENUE_ACTIVE_USD" ;;
    hidden: yes
  }

  dimension: sum_total_advance_purchased_active_usd {
    type: number
    sql: ${TABLE}."SUM_TOTAL_ADVANCE_PURCHASED_ACTIVE_USD" ;;
    hidden: yes
  }

  dimension: sum_total_advance_outstanding_usd {
    type: number
    sql: ${TABLE}."SUM_TOTAL_ADVANCE_OUTSTANDING_USD" ;;
    hidden: yes
  }

  dimension: is_eligible_for_advance {
    type: yesno
    sql: ${TABLE}."IS_ELIGIBLE_FOR_ADVANCE" ;;
    description: "True if contractor is eligible for deel advance"
  }


  measure: count {
    type: count
    drill_fields: [day_date, contractor_id, contractor.name, contractor.legal_company_name]
  }

  measure: count_distinct {
    type: count_distinct
    sql: ${contractor_id} ;;
    drill_fields: [day_date, contractor_id, contractor.name, contractor.legal_company_name]
  }

  measure: count_distinct_dates {
    type: count_distinct
    sql: ${day_date} ;;
    drill_fields: [day_date, contractor_id]
    description: "Divide 'active' measures by this if not using 'is_last_month_or_now'."
  }

  measure: active_contracts {
    type: sum
    precision: 2
    sql: ${count_total_contracts_active} ;;
    drill_fields: [day_date, contractor_id, contractor.name, contractor.legal_company_name]
    description: "Active contracts on a given day."
  }

  measure: active_eor_contracts {
    type: sum
    precision: 2
    sql: ${count_eor_contracts_active} ;;
    drill_fields: [day_date, contractor_id]
    description: "Active EOR contracts on a given day."
  }

  measure: active_milestone_contracts {
    type: sum
    precision: 2
    sql: ${count_milestone_contracts_active} ;;
    drill_fields: [day_date, contractor_id]
    description: "Active milestone contracts on a given day."
  }

  measure: active_fixed_contracts {
    type: sum
    precision: 2
    sql: ${count_fixed_contracts_active} ;;
    drill_fields: [day_date, contractor_id]
    description: "Active fixed contracts on a given day."
  }

  measure: active_payg_contracts {
    type: sum
    precision: 2
    sql: ${count_payg_contracts_active} ;;
    drill_fields: [day_date, contractor_id]
    description: "Active payg contracts on a given day."
  }

  measure: active_shielded_contracts {
    type: sum
    precision: 2
    sql: ${count_active_shielded_contracts} ;;
    drill_fields: [day_date]
    description: "Active Shielded Contracts on a given day."
  }

  measure: effective_eor_contracts {
    type: sum
    precision: 2
    sql: ${count_eor_contracts_effective} ;;
    drill_fields: [day_date, contractor_id, client.name,organization.company_name]
    description: "Active EOR contracts effective on a given day."
  }

  measure: total_invoices_paid_at {
    type: sum
    precision: 2
    sql: ${count_total_invoices_paid_at} ;;
    drill_fields: [day_date, contractor_id]
  }

  measure: contractor_invoices_paid_at {
    type: sum
    precision: 2
    sql: ${count_contractor_invoices_paid_at} ;;
    drill_fields: [day_date, contractor_id]
  }

  measure: contractor_invoices_paid_at_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_contractor_invoices_paid_at_usd} ;;
    drill_fields: [day_date, contractor_id]
  }

  measure: contractor_fx_invoices_paid_at {
    type: sum
    precision: 2
    sql: ${count_contractor_fx_invoices_paid_at} ;;
    drill_fields: [day_date, contractor_id]
  }

  measure: fx_invoices_paid_at_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_contractor_fx_invoices_paid_at_usd} ;;
    drill_fields: [day_date, contractor_id]
  }

  measure: deel_invoices_paid_at {
    type: sum
    precision: 2
    sql: ${count_deel_invoices_paid_at} ;;
    drill_fields: [day_date, contractor_id]
  }

  measure: deel_invoices_paid_at_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_deel_invoices_paid_at_usd} ;;
    drill_fields: [day_date, contractor_id]
  }

  measure: deel_fx_invoices_paid_at {
    type: sum
    precision: 2
    sql: ${count_deel_fx_invoices_paid_at} ;;
    drill_fields: [day_date, contractor_id]
  }

  measure: deel_fx_invoices_paid_at_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_deel_fx_invoices_paid_at_usd} ;;
    drill_fields: [day_date, contractor_id]
  }

  measure: mass_pay_invoices_paid_at {
    type: sum
    precision: 2
    sql: ${count_mass_pay_invoices_paid_at} ;;
    drill_fields: [day_date, contractor_id]
  }

  measure: mass_pay_invoices_paid_at_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_mass_pay_invoices_paid_at_usd} ;;
    drill_fields: [day_date, contractor_id]
  }

  measure: mass_pay_fx_invoices_paid_at {
    type: sum
    precision: 2
    sql: ${count_mass_pay_fx_invoices_paid_at} ;;
    drill_fields: [day_date, contractor_id]
  }

  measure: mass_pay_fx_invoices_paid_at_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_mass_pay_fx_invoices_paid_at_usd} ;;
    drill_fields: [day_date, contractor_id]
  }

  measure: total_advances_active {
    type: sum
    precision: 2
    sql: ${count_total_advances_active} ;;
    drill_fields: [day_date, contractor_id]
  }

  measure: total_advance_amount_active_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_total_advance_amount_active_usd} ;;
    drill_fields: [day_date, contractor_id]
  }

  measure: total_advance_revenue_active_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_total_advance_revenue_active_usd} ;;
    drill_fields: [day_date, contractor_id]
  }

  measure: total_advance_purchased_active_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_total_advance_purchased_active_usd} ;;
    drill_fields: [day_date, contractor_id]
  }

  measure: total_advance_outstanding_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_total_advance_outstanding_usd} ;;
    drill_fields: [day_date, contractor_id]
  }

}
