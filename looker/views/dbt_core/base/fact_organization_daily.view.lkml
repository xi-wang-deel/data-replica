view: fact_organization_daily {
  sql_table_name: dbt_core.fact_organization_daily ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'TREVOR_PAHIGIAN' ;;
## Created date:11/29/23;;
## Updated date:11/29/23;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      organization_id,
      date_date
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "unique key"
  }

  dimension: is_week_last_day_or_now {
    group_label: "Date Booleans"
    type: yesno
    sql: ${TABLE}.is_week_last_day_or_now ;;
    description: ""
  }

  dimension: is_month_last_day_or_now {
    group_label: "Date Booleans"
    type: yesno
    sql: ${TABLE}.is_month_last_day_or_now ;;
    description: ""
  }

  dimension: is_quarter_last_day_or_now {
    group_label: "Date Booleans"
    type: yesno
    sql: ${TABLE}.is_quarter_last_day_or_now ;;
    description: ""
  }

  dimension: is_year_last_day_or_now {
    group_label: "Date Booleans"
    type: yesno
    sql: ${TABLE}.is_year_last_day_or_now ;;
    description: ""
  }

  dimension: is_organization_active {
    group_label: "Organization Booleans"
    type: yesno
    sql: ${TABLE}.is_organization_active ;;
    description: "Returns TRUE if an organization has either revenue above 0 or contracts active above 0 in a given day"
  }

  dimension_group: date {
    group_label: "Date Dimensions"
    type: time
    timeframes: [raw, hour_of_day, date, day_of_month, day_of_week, day_of_week_index, day_of_year, week, month, month_name, month_num, quarter, quarter_of_year, year]
    sql: ${TABLE}.date ;;
    description: "Day that the activity occurred for a given organization"
  }

  dimension: organization_id {
    hidden: yes
    type: string
    sql: ${TABLE}.organization_id ;;
    description: ""
  }

  dimension: account_id {
    hidden: yes
    type: string
    sql: ${TABLE}.account_id ;;
    description: ""
  }

  dimension: account_owner_id {
    hidden: yes
    type: string
    sql: ${TABLE}.account_owner_id ;;
    description: ""
  }

  dimension: contracts_active {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.contracts_active ;;
    description: "Total number of contracts active for an organization on a given day"
  }

  dimension: eor_contracts_active {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.eor_contracts_active ;;
    description: "Number of EOR contracts active for an organization on a given day"
  }

  dimension: milestone_contracts_active {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.milestone_contracts_active ;;
    description: "Number of Milestone contracts active for an organization on a given day"
  }

  dimension: fixed_contracts_active {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.fixed_contracts_active ;;
    description: "Number of Fixed IC contracts active for an organization on a given day"
  }

  dimension: payg_contracts_active {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.payg_contracts_active ;;
    description: "Number of Payg contracts active for an organization on a given day"
  }

  dimension: shielded_contracts_active {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.shielded_contracts_active ;;
    description: "Number of Shielded contracts active for an organization on a given day"
  }

  dimension: hris_contracts_active {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.hris_contracts_active ;;
    description: "Number of HRIS contracts active for an organization on a given day"
  }

  dimension: gp_contracts_active {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.gp_contracts_active ;;
    description: "Number of GP contracts active for an organization on a given day"
  }

  dimension: peo_contracts_active {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.peo_contracts_active ;;
    description: "Number of PEO contracts active for an organization on a given day"
  }

  dimension: terminations {
    group_label: "Contract Terminations Dimensions"
    type: number
    sql: ${TABLE}.terminations ;;
    description: "Number of contract terminations (completed) for an organization on a given day. This included both IC and EOR terminations."
  }

  dimension: terminations_addressable {
    group_label: "Contract Terminations Dimensions"
    type: number
    sql: ${TABLE}.terminations_addressable ;;
    description: "Number of terminations completed on a given day, and having a value of TRUE for is_addressable"
  }

  dimension: eor_contracts_gp_migrated {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}.eor_contracts_gp_migrated ;;
    description: "Number of EOR contracts migrated to GP for an organization on a given day, we utilize the migration date to capture this activity"
  }

  dimension: engage_plugins_active {
    group_label: "Product Usage Dimensions"
    type: number
    sql: ${TABLE}.engage_plugins_active ;;
    description: "Number of Deel Engage Plugins active"
  }

  dimension: equities_created {
    group_label: "Product Usage Dimensions"
    type: number
    sql: ${TABLE}.equities_created ;;
    description: "Number of Equity records created in the specified period"
  }

  dimension: api_calls_requested {
    group_label: "Product Usage Dimensions"
    type: number
    sql: ${TABLE}.api_calls_requested ;;
    description: "Number of API calls made by an organization on a given day"
  }

  dimension: benefits_active {
    group_label: "Contract Add-on Dimensions"
    type: number
    sql: ${TABLE}.benefits_active ;;
    description: "Number of contracts with an active Benefits Add-on for an organization on a given day"
  }

  dimension: shield_active {
    group_label: "Contract Add-on Dimensions"
    type: number
    sql: ${TABLE}.shield_active ;;
    description: "Number of contracts with an active Shield Add-on for an organization on a given day"
  }

  dimension: hofy_active {
    group_label: "Contract Add-on Dimensions"
    type: number
    sql: ${TABLE}.hofy_active ;;
    description: "Number of contracts with an active Hofy Add-on for an organization on a given day"
  }

  dimension: wework_active {
    group_label: "Contract Add-on Dimensions"
    type: number
    sql: ${TABLE}.wework_active ;;
    description: "Number of contracts with an active WeWork Add-on for an organization on a given day"
  }

  dimension: nda_active {
    group_label: "Contract Add-on Dimensions"
    type: number
    sql: ${TABLE}.nda_active ;;
    description: "Number of contracts with an active NDA Add-on for an organization on a given day"
  }

  dimension: background_check_active {
    group_label: "Contract Add-on Dimensions"
    type: number
    sql: ${TABLE}.background_check_active ;;
    description: "Number of contracts with an active Background Checks Add-on for an organization on a given day"
  }

  dimension: deel_cards_active {
    group_label: "Product Usage Dimensions"
    type: number
    sql: ${TABLE}.deel_cards_active ;;
    description: ""
  }

  dimension: deel_advances_used {
    group_label: "Product Usage Dimensions"
    type: number
    sql: ${TABLE}.deel_advances_used ;;
    description: ""
  }

  dimension: tickets_created {
    group_label: "ZD Ticket Dimensions"
    type: number
    sql: ${TABLE}.tickets_created ;;
    description: "Number of Zendesk tickets created for an organization on a given day"
  }

  dimension: reviews_submitted {
    group_label: "CSAT Dimensions"
    type: number
    sql: ${TABLE}.reviews_submitted ;;
    description: "Total number of CSAT reviews recorded for an organization on a given day"
  }

  dimension: good_reviews_submitted {
    group_label: "CSAT Dimensions"
    type: number
    sql: ${TABLE}.good_reviews_submitted ;;
    description: "Number of Good CSAT reviews recorded for an organization on a given day"
  }

  dimension: bad_reviews_submitted {
    group_label: "CSAT Dimensions"
    type: number
    sql: ${TABLE}.bad_reviews_submitted ;;
    description: "Number of Bad CSAT reviews recorded for an organization on a given day"
  }

  dimension: neutral_reviews_submitted {
    group_label: "CSAT Dimensions"
    type: number
    sql: ${TABLE}.neutral_reviews_submitted ;;
    description: "Number of Nuetral CSAT reviews recorded for an organization on a given day"
  }

  dimension: invoices_paid {
    group_label: "Invoice Dimensions"
    type: number
    sql: ${TABLE}.invoices_paid ;;
    description: "Total number of invoices paid for an organization on a given day"
  }

  dimension: contractor_invoices_paid {
    group_label: "Invoice Dimensions"
    type: number
    sql: ${TABLE}.contractor_invoices_paid ;;
    description: "Number of Contractor invoices paid for an organization on a given day"
  }

  dimension: contractor_amount_usd_paid {
    group_label: "Invoice Dimensions"
    type: number
    sql: ${TABLE}.contractor_amount_usd_paid ;;
    description: "Amount paid on Contractor invoices for an organization on a given day (in usd)"
  }

  dimension: contractor_fx_invoices_paid {
    group_label: "Invoice Dimensions"
    type: number
    sql: ${TABLE}.contractor_fx_invoices_paid ;;
    description: "Number of Contractor FX invoices paid for an organization on a given day"
  }

  dimension: contractor_fx_amount_usd_paid {
    group_label: "Invoice Dimensions"
    type: number
    sql: ${TABLE}.contractor_fx_amount_usd_paid ;;
    description: "Amount paid on Contractor FX invoices for an organization on a given day (in usd)"
  }

  dimension: deel_invoices_paid {
    group_label: "Invoice Dimensions"
    type: number
    sql: ${TABLE}.deel_invoices_paid ;;
    description: "Number of Deel invoices paid for an organization on a given day"
  }

  dimension: deel_amount_usd_paid {
    group_label: "Invoice Dimensions"
    type: number
    sql: ${TABLE}.deel_amount_usd_paid ;;
    description: "Amount paid on Deel invoices for an organization on a given day (in usd)"
  }

  dimension: deel_fx_invoices_paid {
    group_label: "Invoice Dimensions"
    type: number
    sql: ${TABLE}.deel_fx_invoices_paid ;;
    description: "Number of Deel FX paid for an organization on a given day"
  }

  dimension: deel_fx_amount_usd_paid {
    group_label: "Invoice Dimensions"
    type: number
    sql: ${TABLE}.deel_fx_amount_usd_paid ;;
    description: "Amount paid on Deel FX invoices for an organization on a given day (in usd)"
  }

  dimension: mass_pay_invoices_paid {
    group_label: "Invoice Dimensions"
    type: number
    sql: ${TABLE}.mass_pay_invoices_paid ;;
    description: "Number of Mass Pay invoices paid for an organization on a given day"
  }

  dimension: mass_pay_amount_usd_paid {
    group_label: "Invoice Dimensions"
    type: number
    sql: ${TABLE}.mass_pay_amount_usd_paid ;;
    description: "Amount paid on Mass Pay invoices for an organization on a given day (in usd)"
  }

  dimension: mass_pay_fx_invoices_paid {
    group_label: "Invoice Dimensions"
    type: number
    sql: ${TABLE}.mass_pay_fx_invoices_paid ;;
    description: "Number of Mass Pay FX invoices paid for an organization on a given day"
  }

  dimension: mass_pay_fx_amount_usd_paid {
    group_label: "Invoice Dimensions"
    type: number
    sql: ${TABLE}.mass_pay_fx_amount_usd_paid ;;
    description: "Amount paid on Mass Pay FX invoices for an organization on a given day (in usd)"
  }

  dimension: gmv_amount_usd {
    group_label: "GMV Dimensions"
    value_format_name: currency_value_format
    type: number
    sql: ${TABLE}.gmv_amount_usd ;;
    description: "Total amount (USD) of Gross Merchandise Value for an organization in a given day, considering invoices that are paid, processing, pending, and open"
  }

  dimension: gmv_paid_amount_usd {
    group_label: "GMV Dimensions"
    value_format_name: currency_value_format
    type: number
    sql: ${TABLE}.gmv_paid_amount_usd ;;
    description: "Total amount (USD) of Gross Merchandise Value for an organization in a given day, considering invoices that are paid only"
  }

  dimension: gmv_processing_amount_usd {
    group_label: "GMV Dimensions"
    value_format_name: currency_value_format
    type: number
    sql: ${TABLE}.gmv_processing_amount_usd ;;
    description: "Total amount (USD) of Gross Merchandise Value for an organization in a given day, considering invoices that are processing only"
  }

  dimension: gmv_pending_amount_usd {
    group_label: "GMV Dimensions"
    value_format_name: currency_value_format
    type: number
    sql: ${TABLE}.gmv_pending_amount_usd ;;
    description: "Total amount (USD) of Gross Merchandise Value for an organization in a given day, considering invoices that are pending only"
  }

  dimension: gmv_open_amount_usd {
    group_label: "GMV Dimensions"
    value_format_name: currency_value_format
    type: number
    sql: ${TABLE}.gmv_open_amount_usd ;;
    description: "Total amount (USD) of Gross Merchandise Value for an organization in a given day, considering invoices that are open only"
  }

  dimension: revenue_usd {
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.revenue_usd ;;
    description: "Total revenue recognized for an organization on a given day"
  }

  dimension: mrr_usd {
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.mrr_usd ;;
    description: "Total MRR recognized for an organization on a given day, revenue where is_mrr = true"
  }

  dimension: arr_usd {
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.arr_usd ;;
    description: "Total ARR recognized for an organization on a given day, revenue where is_arr = true and multiplied by 12"
  }

  dimension: eor_revenue_usd {
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.eor_revenue_usd ;;
    description: "Revenue recognized under revenue category 'EOR' for an organization on a given day"
  }

  dimension: contractor_revenue_usd {
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.contractor_revenue_usd ;;
    description: "Revenue recognized under revenue category 'Contractor fees' for an organization on a given day"
  }

  dimension: shield_revenue_usd {
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.shield_revenue_usd ;;
    description: "Revenue recognized under revenue category 'Deel shield' for an organization on a given day"
  }

  dimension: equipment_revenue_usd {
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.equipment_revenue_usd ;;
    description: "Revenue recognized under revenue category 'Equipment' for an organization on a given day"
  }

  dimension: dpa_revenue_usd {
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.dpa_revenue_usd ;;
    description: "Revenue recognized under revenue category 'DPA Agreement' for an organization on a given day"
  }

  dimension: premium_revenue_usd {
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.premium_revenue_usd ;;
    description: "Revenue recognized under revenue category 'Premium' for an organization on a given day"
  }

  dimension: other_revenue_usd {
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.other_revenue_usd ;;
    description: "Revenue recognized, outside of the following categories ('EOR', 'Contractor fees', 'Deel shield', 'Equipment', 'DPA Agreement', 'Premium'), for an organization on a given day"
  }

  dimension: eor_mrr_usd {
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.eor_mrr_usd ;;
    description: "MRR recognized under revenue category 'EOR' for an organization on a given day"
  }

  dimension: contractor_mrr_usd {
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.contractor_mrr_usd ;;
    description: "MRR recognized under revenue category 'Contractor fees' for an organization on a given day"
  }

  dimension: shield_mrr_usd {
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.shield_mrr_usd ;;
    description: "MRR recognized under revenue category 'Deel shield' for an organization on a given day"
  }

  dimension: other_mrr_usd {
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.other_mrr_usd ;;
    description: "MRR recognized, outside of the following categories ('EOR', 'Contractor fees', 'Deel shield'), for an organization on a given day"
  }

  dimension: eor_arr_usd {
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.eor_arr_usd ;;
    description: "ARR recognized under revenue category 'EOR' for an organization on a given day"
  }

  dimension: contractor_arr_usd {
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.contractor_arr_usd ;;
    description: "ARR recognized under revenue category 'Contractor fees' for an organization on a given day"
  }

  dimension: shield_arr_usd {
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.shield_arr_usd ;;
    description: "ARR recognized under revenue category 'Deel shield' for an organization on a given day"
  }

  dimension: other_arr_usd {
    group_label: "Revenue Dimensions"
    type: string
    sql: ${TABLE}.other_arr_usd ;;
    description: "ARR recognized, outside of the following categories ('EOR', 'Contractor fees', 'Deel shield'), for an organization on a given day"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    type: count
    drill_fields: [detail*]
  }

#}

}
