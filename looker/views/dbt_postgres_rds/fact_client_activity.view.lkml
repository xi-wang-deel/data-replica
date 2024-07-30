view: client_activity {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.fact_client_activity
    -- if prod -- analytics.dbt_postgres_rds.fact_client_activity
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

  dimension: client_id {
    type: number
    sql: ${TABLE}."CLIENT_ID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: is_month_last_day_or_now {
    type: number
    sql: ${TABLE}."IS_MONTH_LAST_DAY_OR_NOW" ;;
    description: "Use this flag if using '_active' fields to prevent duplication over periods greater than a day."
  }

  dimension: client_buckets {
    type: string
    sql: ${TABLE}."CLIENT_BUCKETS" ;;
    description: "Bucket based on number of contracts from 1, 2-5, 6-10, 11-50, 51-100, 101-200, 201-500, 500+"
  }

  dimension: count_total_contracts_active {
    type: number
    sql: ${TABLE}."COUNT_TOTAL_CONTRACTS_ACTIVE" ;;
    description: "Active contracts on a given day."
  }

  dimension: count_total_contracts_active_w_visa {
    type: number
    sql: ${TABLE}."COUNT_TOTAL_CONTRACTS_ACTIVE_W_WORK_VISA" ;;
    description: "Active contracts on a given day with work visa."
    hidden: yes
  }

  dimension: count_total_contracts_active_w_mob_mgmt_fee_subscription {
    type: number
    sql: ${TABLE}."COUNT_TOTAL_CONTRACTS_ACTIVE_W_MOB_MGMT_FEE_SUBSCRIPTION" ;;
    description: "Active contracts on a given day with mobility management fee subscription."
    hidden: yes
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

  dimension: count_gp_contracts_active {
    type: number
    sql: ${TABLE}."COUNT_GP_CONTRACTS_ACTIVE" ;;
    description: "Active GP contracts on a given day."
    hidden: yes
  }

  dimension: count_contractor_contracts_active {
    type: number
    sql: ${TABLE}."COUNT_CONTRACTOR_CONTRACTS_ACTIVE" ;;
    description: "Active IC contracts on a given day."
    hidden: yes
  }

  dimension: count_direct_employee_contracts_active {
    type: number
    sql: ${TABLE}."COUNT_DIRECT_EMPLOYEE_CONTRACTS_ACTIVE" ;;
    description: "Active HR Direct Employee contracts on a given day."
    hidden: yes
  }

  dimension: count_eor_contracts_active_w_work_visa {
    type: number
    sql: ${TABLE}."COUNT_EOR_CONTRACTS_ACTIVE_W_WORK_VISA" ;;
    description: "Active EOR contracts on a given day with work visa."
    hidden: yes
  }

  dimension: count_eor_contracts_active_w_mob_mgmt_fee_subscription {
    type: number
    sql: ${TABLE}."COUNT_EOR_CONTRACTS_ACTIVE_W_MOB_MGMT_FEE_SUBSCRIPTION" ;;
    description: "Active EOR contracts on a given day with mobility management fee subscription."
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

   dimension: count_shield_msas_active {
    type: number
    sql: ${TABLE}."COUNT_SHIELD_MSAS_ACTIVE" ;;
    description: "Active Shield MSAs on a given day."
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

  dimension: client_tier_buckets {
    type: tier
    tiers: [1,2,6,11,51,101,201,501]
    style: integer
    sql: ${count_total_contracts_active} ;;
  }

  measure: count {
    type: count
    drill_fields: [day_date, client_id]
  }

  measure: count_distinct {
    type: count_distinct
    sql: ${client_id} ;;
    drill_fields: [day_date, client_id, client.name,organization.company_name]
  }

  measure: count_distinct_dates {
    type: count_distinct
    sql: ${day_date} ;;
    drill_fields: [day_date, client_id]
    description: "Divide 'active' measures by this if not using 'is_last_month_or_now'."
  }

  measure: active_contracts {
    type: sum
    precision: 2
    sql: ${count_total_contracts_active} ;;
    drill_fields: [day_date, client_id, client.name,organization.company_name]
    description: "Active contracts on a given day."
  }

  measure: active_contracts_w_visa {
    type: sum
    precision: 2
    sql: ${count_total_contracts_active_w_visa} ;;
    drill_fields: [day_date, client_id, client.name,organization.company_name]
    description: "Active contracts on a given day with a work visa."
  }

  measure: active_contracts_w_mob_mgmt_fee_subscription {
    type: sum
    precision: 2
    sql: ${count_total_contracts_active_w_mob_mgmt_fee_subscription} ;;
    drill_fields: [day_date, client_id, client.name,organization.company_name]
    description: "Active contracts on a given day with a mobility management fee subscription."
  }

  measure: avg_active_contracts {
    type: average
    precision: 2
    value_format: "0.00"
    sql: ${count_total_contracts_active} ;;
    drill_fields: [day_date, client_id]
  }

  measure: median_active_contracts {
    type: median
    precision: 2
    value_format: "0.00"
    sql: ${count_total_contracts_active} ;;
    drill_fields: [day_date, client_id]
  }

  measure: active_eor_contracts {
    type: sum
    precision: 2
    sql: ${count_eor_contracts_active} ;;
    drill_fields: [day_date, client_id, client.name,organization.company_name]
    description: "Active EOR contracts on a given day."
  }

  measure: active_gp_contracts {
    type: sum
    precision: 2
    sql: ${count_gp_contracts_active} ;;
    drill_fields: [day_date, client_id, client.name,organization.company_name]
    description: "Active GP contracts on a given day."
  }

  measure: active_contractor_contracts {
    type: sum
    precision: 2
    sql: ${count_contractor_contracts_active} ;;
    drill_fields: [day_date, client_id, client.name,organization.company_name]
    description: "Active IC contracts on a given day."
  }

  measure: active_direct_employee_contracts {
    type: sum
    precision: 2
    sql: ${count_direct_employee_contracts_active} ;;
    drill_fields: [day_date, client_id, client.name,organization.company_name]
    description: "Active HR Direct Employee contracts on a given day."
  }

  measure: active_eor_contracts_w_work_visa {
    type: sum
    precision: 2
    sql: ${count_eor_contracts_active_w_work_visa} ;;
    drill_fields: [day_date, client_id, client.name,organization.company_name]
    description: "Active EOR contracts on a given day with work visa."
  }

  measure: active_eor_contracts_w_mob_mgmt_fee_subscription {
    type: sum
    precision: 2
    sql: ${count_eor_contracts_active_w_mob_mgmt_fee_subscription} ;;
    drill_fields: [day_date, client_id, client.name,organization.company_name]
    description: "Active EOR contracts on a given day with a mobility management fee subscription."
  }

  measure: active_milestone_contracts {
    type: sum
    precision: 2
    sql: ${count_milestone_contracts_active} ;;
    drill_fields: [day_date, client_id, client.name,organization.company_name]
    description: "Active milestone contracts on a given day."
  }


  measure: active_fixed_contracts {
    type: sum
    precision: 2
    sql: ${count_fixed_contracts_active} ;;
    drill_fields: [day_date, client_id, client.name,organization.company_name]
    description: "Active fixed contracts on a given day."
  }

  measure: active_payg_contracts {
    type: sum
    precision: 2
    sql: ${count_payg_contracts_active} ;;
    drill_fields: [day_date, client_id, client.name,organization.company_name]
    description: "Active payg contracts on a given day."
  }

  measure: active_shield_msas {
    type: sum
    precision: 2
    sql: ${count_shield_msas_active} ;;
    drill_fields: [day_date, client_id, client.name,organization.company_name]
    description: "Active Shield MSAs on a given day."
  }

  measure: active_shielded_contracts {
    type: sum
    precision: 2
    sql: ${count_active_shielded_contracts} ;;
    drill_fields: [day_date, client_id, client.name,organization.company_name]
    description: "Active Shielded Contracts on a given day."
  }

  measure: effective_eor_contracts {
    type: sum
    precision: 2
    sql: ${count_eor_contracts_effective} ;;
    drill_fields: [day_date, client_id, client.name,organization.company_name]
    description: "Active EOR contracts effective on a given day."
  }

  measure: total_invoices_paid_at {
    type: sum
    precision: 2
    value_format: "0.00"
    sql: ${count_total_invoices_paid_at} ;;
    drill_fields: [day_date, client_id, client.name,organization.company_name]
  }

  measure: contractor_invoices_paid_at {
    type: sum
    precision: 2
    sql: ${count_contractor_invoices_paid_at} ;;
    drill_fields: [day_date, client_id]
  }

  measure: contractor_invoices_paid_at_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_contractor_invoices_paid_at_usd} ;;
    drill_fields: [day_date, client_id]
  }

  measure: contractor_fx_invoices_paid_at {
    type: sum
    precision: 2
    sql: ${count_contractor_fx_invoices_paid_at} ;;
    drill_fields: [day_date, client_id]
  }

  measure: fx_invoices_paid_at_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_contractor_fx_invoices_paid_at_usd} ;;
    drill_fields: [day_date, client_id]
  }

  measure: deel_invoices_paid_at {
    type: sum
    precision: 2
    sql: ${count_deel_invoices_paid_at} ;;
    drill_fields: [day_date, client_id]
  }

  measure: deel_invoices_paid_at_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_deel_invoices_paid_at_usd} ;;
    drill_fields: [day_date, client_id]
  }

  measure: deel_fx_invoices_paid_at {
    type: sum
    precision: 2
    sql: ${count_deel_fx_invoices_paid_at} ;;
    drill_fields: [day_date, client_id]
  }

  measure: deel_fx_invoices_paid_at_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_deel_fx_invoices_paid_at_usd} ;;
    drill_fields: [day_date, client_id]
  }

  measure: mass_pay_invoices_paid_at {
    type: sum
    precision: 2
    sql: ${count_mass_pay_invoices_paid_at} ;;
    drill_fields: [day_date, client_id]
  }

  measure: mass_pay_invoices_paid_at_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_mass_pay_invoices_paid_at_usd} ;;
    drill_fields: [day_date, client_id]
  }

  measure: mtd_mass_pay_invoices_paid_at_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: case
          when date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${day_raw}) then ${sum_mass_pay_invoices_paid_at_usd}
          else 0
        end;;
    drill_fields: [day_date, client_id]
  }

  measure: mass_pay_fx_invoices_paid_at {
    type: sum
    precision: 2
    sql: ${count_mass_pay_fx_invoices_paid_at} ;;
    drill_fields: [day_date, client_id]
  }

  measure: mass_pay_fx_invoices_paid_at_usd {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${sum_mass_pay_fx_invoices_paid_at_usd} ;;
    drill_fields: [day_date, client_id]
  }

}
