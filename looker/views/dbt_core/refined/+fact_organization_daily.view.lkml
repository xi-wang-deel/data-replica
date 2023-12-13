include: "/looker/views/dbt_core/base/fact_organization_daily.view.lkml"

view: +fact_organization_daily {

##################
#----CORE MEASURES----#
##################

#{
    measure: count_unique_organizations_active {
      group_label: "Organization Measures"
      type: count_distinct
      filters: [is_organization_active: "yes"]
      sql: ${organization_id} ;;
      description: "The unique number of organizations that are active in a specified period. Active is defined as having revenue or contracts active > 0 in a given day."
    }

    measure: count_contracts_active {
      group_label: "Contract Measures"
      type: sum
      sql: ${TABLE}.contracts_active ;;
      description: "Count of contracts active for an organization on a given day"
      drill_fields: [detail*, count_contracts_active, count_eor_contracts_active, count_milestone_contracts_active, count_fixed_contracts_active, count_payg_contracts_active, count_shielded_contracts_active, count_eor_contracts_active, count_gp_contracts_active, count_hris_contracts_active, count_peo_contracts_active]
    }

    measure: count_eor_contracts_active {
      group_label: "Contract Measures"
      type: sum
      sql: ${TABLE}.eor_contracts_active ;;
      description: "Count of EOR contracts active for an organization on a given day"
    }

    measure: count_milestone_contracts_active {
      group_label: "Contract Measures"
      type: sum
      sql: ${TABLE}.milestone_contracts_active ;;
      description: "Count of Milestone contracts active for an organization on a given day"
    }

    measure: count_fixed_contracts_active {
      group_label: "Contract Measures"
      type: sum
      sql: ${TABLE}.fixed_contracts_active ;;
      description: "Count of Fixed IC contracts active for an organization on a given day"
    }

    measure: count_payg_contracts_active {
      group_label: "Contract Measures"
      type: sum
      sql: ${TABLE}.payg_contracts_active ;;
      description: "Count of Payg contracts active for an organization on a given day"
    }

    measure: count_shielded_contracts_active {
      group_label: "Contract Measures"
      type: sum
      sql: ${TABLE}.shielded_contracts_active ;;
      description: "Count of Shielded contracts active for an organization on a given day"
    }

    measure: count_hris_contracts_active {
      group_label: "Contract Measures"
      type: sum
      sql: ${TABLE}.hris_contracts_active ;;
      description: "Count of HRIS contracts active for an organization on a given day"
    }

    measure: count_gp_contracts_active {
      group_label: "Contract Measures"
      type: sum
      sql: ${TABLE}.gp_contracts_active ;;
      description: "Count of GP contracts active for an organization on a given day"
    }

    measure: count_peo_contracts_active {
      group_label: "Contract Measures"
      type: sum
      sql: ${TABLE}.peo_contracts_active ;;
      description: "Count of PEO contracts active for an organization on a given day"
    }

    measure: count_engage_plugins_active {
      group_label: "Product Usage Measures"
      type: sum
      sql: ${TABLE}.engage_plugins_active ;;
      description: "Count of Deel Engage Plugins active"
    }

    measure: count_equities_created {
      group_label: "Product Usage Measures"
      type: sum
      sql: ${TABLE}.equities_created ;;
      description: "Count of Equity records created in the specified period"
    }

    measure: count_api_calls_requested {
      group_label: "Product Usage Measures"
      type: sum
      sql: ${TABLE}.api_calls_requested ;;
      description: "Count of API calls made by an organization on a given day"
    }

    measure: count_benefits_active {
      group_label: "Contract Add-on Measures"
      type: sum
      sql: ${TABLE}.benefits_active ;;
      description: "Count of contracts with an active Benefits Add-on for an organization on a given day"
    }

    measure: count_shield_active {
      group_label: "Contract Add-on Measures"
      type: sum
      sql: ${TABLE}.shield_active ;;
      description: "Count of contracts with an active Shield Add-on for an organization on a given day"
    }

    measure: count_hofy_active {
      group_label: "Contract Add-on Measures"
      type: sum
      sql: ${TABLE}.hofy_active ;;
      description: "Count of contracts with an active Hofy Add-on for an organization on a given day"
    }

    measure: count_wework_active {
      group_label: "Contract Add-on Measures"
      type: sum
      sql: ${TABLE}.wework_active ;;
      description: "Count of contracts with an active WeWork Add-on for an organization on a given day"
    }

    measure: count_nda_active {
      group_label: "Contract Add-on Measures"
      type: sum
      sql: ${TABLE}.nda_active ;;
      description: "Count of contracts with an active NDA Add-on for an organization on a given day"
    }

    measure: count_background_check_active {
      group_label: "Contract Add-on Measures"
      type: sum
      sql: ${TABLE}.background_check_active ;;
      description: "Count of contracts with an active Background Checks Add-on for an organization on a given day"
    }


    measure: count_reviews_submitted {
      group_label: "CSAT Measures"
      type: sum
      sql: ${TABLE}.reviews_submitted ;;
      description: "Count of CSAT reviews recorded for an organization on a given day"
      drill_fields: [detail*, count_reviews_submitted, count_good_reviews_submitted, count_bad_reviews_submitted, count_neutral_reviews_submitted]
    }

    measure: count_good_reviews_submitted {
      group_label: "CSAT Measures"
      type: sum
      sql: ${TABLE}.good_reviews_submitted ;;
      description: "Count of Good CSAT reviews recorded for an organization on a given day"
    }

    measure: count_bad_reviews_submitted {
      group_label: "CSAT Measures"
      type: sum
      sql: ${TABLE}.bad_reviews_submitted ;;
      description: "Count of Bad CSAT reviews recorded for an organization on a given day"
    }

    measure: count_neutral_reviews_submitted {
      group_label: "CSAT Measures"
      type: sum
      sql: ${TABLE}.neutral_reviews_submitted ;;
      description: "Count of Nuetral CSAT reviews recorded for an organization on a given day"
    }

    measure: count_terminations_executed {
      group_label: "Contract Termination Measures"
      type: sum
      sql: ${TABLE}.terminations_executed ;;
      description: "Count of contract terminations (completed) for an organization on a given day. This included both IC and EOR terminations."
    }

    measure: count_terminations_addressable_executed {
      group_label: "Contract Termination Measures"
      type: sum
      sql: ${TABLE}.terminations_addressable_executed ;;
      description: "Count of terminations completed on a given day, and having a value of TRUE for is_addressable"
    }

    measure: count_eor_contracts_gp_migrated {
      group_label: "Contract Measures"
      type: sum
      sql: ${TABLE}.eor_contracts_gp_migrated ;;
      description: "Count of EOR contracts migrated to GP for an organization on a given day, we utilize the migration date to capture this activity"
    }

    measure: count_deel_cards_active {
      group_label: "Product Usage Measures"
      type: sum
      sql: ${TABLE}.deel_cards_active ;;
      description: ""
    }

    measure: count_deel_advances_used {
      group_label: "Product Usage Measures"
      type: sum
      sql: ${TABLE}.deel_advances_used ;;
      description: ""
    }

    measure: count_tickets_created {
      group_label: "ZD Ticket Measures"
      type: sum
      sql: ${TABLE}.tickets_created ;;
      description: "Count of Zendesk tickets created for an organization on a given day"
      drill_fields: [detail*, count_tickets_created]
    }

    measure: count_invoices_paid {
      group_label: "Invoice Measures"
      type: sum
      sql: ${TABLE}.invoices_paid ;;
      description: "Count of invoices paid for an organization on a given day"
      drill_fields: [detail*, count_invoices_paid, count_contractor_invoices_paid, count_contractor_fx_invoices_paid, count_deel_invoices_paid, count_deel_fx_invoices_paid, count_mass_pay_invoices_paid, count_mass_pay_fx_invoices_paid]
    }

    measure: count_contractor_invoices_paid {
      group_label: "Invoice Measures"
      type: sum
      sql: ${TABLE}.contractor_invoices_paid ;;
      description: "Count of Contractor invoices paid for an organization on a given day"
    }

    measure: sum_contractor_amount_usd_paid {
      group_label: "Invoice Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.contractor_amount_usd_paid ;;
      description: "Sum of the amount paid on Contractor invoices for an organization on a given day (in usd)"
    }

    measure: count_contractor_fx_invoices_paid {
      group_label: "Invoice Measures"
      type: sum
      sql: ${TABLE}.contractor_fx_invoices_paid ;;
      description: "Count of Contractor FX invoices paid for an organization on a given day"
    }

    measure: sum_contractor_fx_amount_usd_paid {
      group_label: "Invoice Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.contractor_fx_amount_usd_paid ;;
      description: "Sum of the amount paid on Contractor FX invoices for an organization on a given day (in usd)"
    }

    measure: count_deel_invoices_paid {
      group_label: "Invoice Measures"
      type: sum
      sql: ${TABLE}.deel_invoices_paid ;;
      description: "Count of Deel invoices paid for an organization on a given day"
    }

    measure: sum_deel_amount_usd_paid {
      group_label: "Invoice Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.deel_amount_usd_paid ;;
      description: "Sum of the amount paid on Deel invoices for an organization on a given day (in usd)"
    }

    measure: count_deel_fx_invoices_paid {
      group_label: "Invoice Measures"
      type: sum
      sql: ${TABLE}.deel_fx_invoices_paid ;;
      description: "Count of Deel FX invoices paid for an organization on a given day"
    }

    measure: sum_deel_fx_amount_usd_paid {
      group_label: "Invoice Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.deel_fx_amount_usd_paid ;;
      description: "Sum of the amount paid on Deel FX invoices for an organization on a given day (in usd)"
    }

    measure: count_mass_pay_invoices_paid {
      group_label: "Invoice Measures"
      type: sum
      sql: ${TABLE}.mass_pay_invoices_paid ;;
      description: "Count of Mass Pay invoices paid for an organization on a given day"
    }

    measure: sum_mass_pay_amount_usd_paid {
      group_label: "Invoice Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.mass_pay_amount_usd_paid ;;
      description: "Sum of the amount paid on Mass Pay invoices for an organization on a given day (in usd)"
    }

    measure: count_mass_pay_fx_invoices_paid {
      group_label: "Invoice Measures"
      type: sum
      sql: ${TABLE}.mass_pay_fx_invoices_paid ;;
      description: "Count of Mass Pay FX invoices paid for an organization on a given day"
    }

    measure: sum_mass_pay_fx_amount_usd_paid {
      group_label: "Invoice Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.mass_pay_fx_amount_usd_paid ;;
      description: "Sum of the amount paid on Mass Pay FX invoices for an organization on a given day (in usd)"
    }

    measure: sum_gmv_amount_usd {
      group_label: "GMV Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.gmv_amount_usd ;;
      description: "Sum of the amount (USD) of Gross Merchandise Value for an organization in a given day, considering invoices that are paid, processing, pending, and open"
    }

    measure: sum_gmv_paid_amount_usd {
      group_label: "GMV Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.gmv_paid_amount_usd ;;
      description: "Sum of the amount (USD) of Gross Merchandise Value for an organization in a given day, considering invoices that are paid only"
    }

    measure: sum_gmv_processing_amount_usd {
      group_label: "GMV Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.gmv_processing_amount_usd ;;
      description: "Sum of the amount (USD) of Gross Merchandise Value for an organization in a given day, considering invoices that are processing only"
    }

    measure: sum_gmv_pending_amount_usd {
      group_label: "GMV Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.gmv_pending_amount_usd ;;
      description: "Sum of the amount (USD) of Gross Merchandise Value for an organization in a given day, considering invoices that are pending only"
    }

    measure: sum_gmv_open_amount_usd {
      group_label: "GMV Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.gmv_open_amount_usd ;;
      description: "Sum of the amount (USD) of Gross Merchandise Value for an organization in a given day, considering invoices that are open only"
    }

    measure: sum_revenue_usd {
      group_label: "Revenue Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.revenue_usd ;;
      description: "Sum of total revenue recognized for an organization on a given day"
      drill_fields: [detail*, sum_revenue_usd, sum_contractor_revenue_usd, sum_eor_revenue_usd, sum_shield_revenue_usd, sum_premium_revenue_usd, sum_equipment_revenue_usd, sum_dpa_revenue_usd, sum_other_revenue_usd]
    }

    measure: sum_mrr_usd {
      group_label: "MRR Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.mrr_usd ;;
      description: "Sum of total MRR recognized for an organization on a given day, revenue where is_mrr = true"
    }

    measure: sum_arr_usd {
      group_label: "ARR Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.arr_usd ;;
      description: "Sum of total ARR recognized for an organization on a given day, revenue where is_arr = true and multiplied by 12"
    }

    measure: sum_eor_revenue_usd {
      group_label: "Revenue Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.eor_revenue_usd ;;
      description: "Sum of revenue recognized under revenue category 'EOR' for an organization on a given day"
    }

    measure: sum_contractor_revenue_usd {
      group_label: "Revenue Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.contractor_revenue_usd ;;
      description: "Sum of revenue recognized under revenue category 'Contractor fees' for an organization on a given day"
    }

    measure: sum_shield_revenue_usd {
      group_label: "Revenue Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.shield_revenue_usd ;;
      description: "Sum of revenue recognized under revenue category 'Deel shield' for an organization on a given day"
    }

    measure: sum_equipment_revenue_usd {
      group_label: "Revenue Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.equipment_revenue_usd ;;
      description: "Sum of revenue recognized under revenue category 'Equipment' for an organization on a given day"
    }

    measure: sum_dpa_revenue_usd {
      group_label: "Revenue Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.dpa_revenue_usd ;;
      description: "Som of revenue recognized under revenue category 'DPA Agreement' for an organization on a given day"
    }

    measure: sum_premium_revenue_usd {
      group_label: "Revenue Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.premium_revenue_usd ;;
      description: "Sum of revenue recognized under revenue category 'Premium' for an organization on a given day"
    }

    measure: sum_other_revenue_usd {
      group_label: "Revenue Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.other_revenue_usd ;;
      description: "Sum of revenue recognized, outside of the following categories ('EOR', 'Contractor fees', 'Deel shield', 'Equipment', 'DPA Agreement', 'Premium'), for an organization on a given day"
    }

    measure: sum_eor_mrr_usd {
      group_label: "MRR Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.eor_mrr_usd ;;
      description: "Sum of MRR recognized under revenue category 'EOR' for an organization on a given day"
    }

    measure: sum_contractor_mrr_usd {
      group_label: "MRR Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.contractor_mrr_usd ;;
      description: "Sum of MRR recognized under revenue category 'Contractor fees' for an organization on a given day"
    }

    measure: sum_shield_mrr_usd {
      group_label: "MRR Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.shield_mrr_usd ;;
      description: "Sum of MRR recognized under revenue category 'Deel shield' for an organization on a given day"
    }

    measure: sum_other_mrr_usd {
      group_label: "MRR Measures"
      type: sum
      sql: ${TABLE}.other_mrr_usd ;;
      description: "Sum of MRR recognized, outside of the following categories ('EOR', 'Contractor fees', 'Deel shield'), for an organization on a given day"
    }

    measure: sum_eor_arr_usd {
      group_label: "ARR Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.eor_arr_usd ;;
      description: "Sum of ARR recognized under revenue category 'EOR' for an organization on a given day"
    }

    measure: sum_contractor_arr_usd {
      group_label: "ARR Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.contractor_arr_usd ;;
      description: "Sum of ARR recognized under revenue category 'Contractor fees' for an organization on a given day"
    }

    measure: sum_shield_arr_usd {
      group_label: "ARR Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.shield_arr_usd ;;
      description: "Sum of ARR recognized under revenue category 'Deel shield' for an organization on a given day"
    }

    measure: sum_other_arr_usd {
      group_label: "ARR Measures"
      value_format_name: currency_value_format
      type: sum
      sql: ${TABLE}.other_arr_usd ;;
      description: "Sum of ARR recognized, outside of the following categories ('EOR', 'Contractor fees', 'Deel shield'), for an organization on a given day"
    }

#}




##################
#----Active Contract Dynamic Behavior ----#
##################
#{

  dimension: dynamic_date_field{
    label: "{%
    if parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Quarterly' %}Quarters{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Yearly' %}Years{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Monthly' %}Months{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Weekly' %}Weeks{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Daily' %}Days{%
    else %}Dynamic Date Field{%
    endif %}"
    group_label: "Dynamic Fields"
    description: "Date field that can be set to a specified aggregate level via parameter selection."
    sql:
    {% if parameters.date_granularity_param._parameter_value == 'Daily' %}
      ${date_date}
    {% elsif parameters.date_granularity_param._parameter_value == 'Weekly' %}
      ${date_week}
    {% elsif parameters.date_granularity_param._parameter_value == 'Monthly' %}
      ${date_month}
    {% elsif parameters.date_granularity_param._parameter_value == 'Quarterly' %}
      ${date_quarter}
    {% elsif parameters.date_granularity_param._parameter_value == 'Yearly' %}
      ${date_year}
    {% else %}
      ${date_date}
    {% endif %} ;;
  }

  dimension: contracts_active_eow {
    group_label: "Contract Measures"
    hidden: yes
    type: number
    sql: iff(${is_week_last_day_or_now} = true, ${contracts_active}, 0) ;;
    description: "Number of contracts active for an organization on the last day of a given week, or the current day"
  }

  dimension: contracts_active_eom {
    group_label: "Contract Measures"
    hidden: yes
    type: number
    sql: iff(${is_month_last_day_or_now} = true, ${contracts_active}, 0) ;;
    description: "Number of contracts active for an organization on the last day of a given month, or the current day"
  }

  dimension: contracts_active_eoq {
    group_label: "Contract Measures"
    hidden: yes
    type: number
    sql: iff(${is_quarter_last_day_or_now} = true, ${contracts_active}, 0) ;;
    description: "Number of contracts active for an organization on the last day of a given quarter, or the current day"
  }

  dimension: contracts_active_eoy {
    group_label: "Contract Measures"
    hidden: yes
    type: number
    sql: iff(${is_year_last_day_or_now} = true, ${contracts_active}, 0) ;;
    description: "Number of contracts active for an organization on the last day of a given year, or the current day"
  }

  measure: count_contracts_active_dynamic {
    group_label: "Contract Measures"
    label: "{%
    if parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Quarterly' %}Count Contracts Active EOQ{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Yearly' %}Count Contracts Active EOY{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Monthly' %}Count Contracts Active EOM{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Weekly' %}Count Contracts Active EOW{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Daily' %}Count Contracts Active{%
    else %}Count Contracts Active Dynamic{%
    endif %}"
    type: sum
    description: "Dynamic field to select either contracts active by day, end of week (EOW), EOM, EOQ, and EOY"
    sql:
        {% if parameters.date_granularity_param._parameter_value == 'Daily' %}
          ${contracts_active}
        {% elsif parameters.date_granularity_param._parameter_value == 'Weekly' %}
          ${contracts_active_eow}
        {% elsif parameters.date_granularity_param._parameter_value == 'Monthly' %}
          ${contracts_active_eom}
        {% elsif parameters.date_granularity_param._parameter_value == 'Quarterly' %}
          ${contracts_active_eoq}
        {% elsif parameters.date_granularity_param._parameter_value == 'Yearly' %}
          ${contracts_active_eoy}
        {% else %}
          ${contracts_active}
        {% endif %} ;;
  }



  dimension: engage_plugins_active_eow {
    group_label: "Contract Measures"
    hidden: yes
    type: number
    sql: iff(${is_week_last_day_or_now} = true, ${engage_plugins_active}, 0) ;;
    description: "Number of contracts active for an organization on the last day of a given week, or the current day"
  }

  dimension: engage_plugins_active_eom {
    group_label: "Contract Measures"
    hidden: yes
    type: number
    sql: iff(${is_month_last_day_or_now} = true, ${engage_plugins_active}, 0) ;;
    description: "Number of contracts active for an organization on the last day of a given month, or the current day"
  }

  dimension: engage_plugins_active_eoq {
    group_label: "Contract Measures"
    hidden: yes
    type: number
    sql: iff(${is_quarter_last_day_or_now} = true, ${engage_plugins_active}, 0) ;;
    description: "Number of contracts active for an organization on the last day of a given quarter, or the current day"
  }

  dimension: engage_plugins_active_eoy {
    group_label: "Contract Measures"
    hidden: yes
    type: number
    sql: iff(${is_year_last_day_or_now} = true, ${engage_plugins_active}, 0) ;;
    description: "Number of contracts active for an organization on the last day of a given year, or the current day"
  }

  measure: count_enage_plugins_active_dynamic {
    group_label: "Product Usage Measures"
    label: "{%
    if parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Quarterly' %}Count Engage Plugins Active EOQ{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Yearly' %}Count Engage Plugins Active EOY{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Monthly' %}Count Engage Plugins Active EOM{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Weekly' %}Count Engage Plugins Active EOW{%
    elsif parameters.date_granularity_param._is_filtered and parameters.date_granularity_param._parameter_value == 'Daily' %}Count Engage Plugins Active{%
    else %}Count Engage Plugins Active Dynamic{%
    endif %}"
    type: sum
    description: "Dynamic field to select either engage plugins active by day, end of week (EOW), EOM, EOQ, and EOY"
    sql:
        {% if parameters.date_granularity_param._parameter_value == 'Daily' %}
          ${engage_plugins_active}
        {% elsif parameters.date_granularity_param._parameter_value == 'Weekly' %}
          ${engage_plugins_active_eow}
        {% elsif parameters.date_granularity_param._parameter_value == 'Monthly' %}
          ${engage_plugins_active_eom}
        {% elsif parameters.date_granularity_param._parameter_value == 'Quarterly' %}
          ${engage_plugins_active_eoq}
        {% elsif parameters.date_granularity_param._parameter_value == 'Yearly' %}
          ${engage_plugins_active_eoy}
        {% else %}
          ${engage_plugins_active}
        {% endif %} ;;
  }


#}


##################
#----KPI Parameter ----#
##################
#{

  parameter: fact_organization_kpi_selector {
    view_label: "Parameters KPI"
    type: unquoted
    allowed_value: {
      label: "Zendesk Tickets Created"
      value: "zendesk_tickets"
    }
    allowed_value: {
      label: "Revenue USD"
      value: "revenue_usd"
    }
    allowed_value: {
      label: "CSAT Reviews Submitted"
      value: "reviews_submitted"
    }
    allowed_value: {
      label: "ARR USD"
      value: "arr_usd"
    }
    allowed_value: {
      label: "GMV USD"
      value: "gmv_usd"
    }
    allowed_value: {
      label: "Organizations Active"
      value: "organizations_active"
    }
    allowed_value: {
      label: "GP Migrations"
      value: "gp_migrations"
    }
    allowed_value: {
      label: "Contracts Active"
      value: "contracts_active"
    }
    allowed_value: {
      label: "Equities Created"
      value: "equities_created"
    }
    allowed_value: {
      label: "API Requests"
      value: "api_requests"
    }
    allowed_value: {
      label: "Engage Plugins Active"
      value: "enagge_plugins_active"
    }
  }

  measure: kpi_dynamic {
    group_label: "KPI Measures Dynamic"
    label: "{%
    if fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'zendesk_tickets' %}Zendesk Tickets Created{%
    elsif fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'revenue_usd' %}Revenue USD{%
    elsif fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'reviews_submitted' %}CSAT Reviews Submitted{%
    elsif fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'arr_usd' %}ARR USD{%
    elsif fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'gmv_usd' %}GMV USD{%
    elsif fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'organizations_active' %}Organizations Active{%
    elsif fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'gp_migrations' %}GP Migrations{%
    elsif fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'contracts_active' %}Contracts Active{%
    elsif fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'equities_created' %}Equities Created{%
    elsif fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'api_requests' %}API Requests{%
    elsif fact_organization_kpi_selector._is_filtered and fact_organization_kpi_selector._parameter_value == 'enagge_plugins_active' %}Engage Plugins Active{%
    else %}KPI Dynamic{%
    endif %}"
    type: number
    description: "Dynamic KPI field to switch between different KPI metrics"
    sql:
      {% if fact_organization_kpi_selector._parameter_value == "zendesk_tickets" %}
        ${count_tickets_created}
      {% elsif fact_organization_kpi_selector._parameter_value == "revenue_usd" %}
        ${sum_revenue_usd}
      {% elsif fact_organization_kpi_selector._parameter_value == "reviews_submitted" %}
        ${count_reviews_submitted}
      {% elsif fact_organization_kpi_selector._parameter_value == "arr_usd" %}
        ${sum_arr_usd}
      {% elsif fact_organization_kpi_selector._parameter_value == "gmv_usd" %}
        ${sum_gmv_amount_usd}
      {% elsif fact_organization_kpi_selector._parameter_value == "organizations_active" %}
        ${count_unique_organizations_active}
      {% elsif fact_organization_kpi_selector._parameter_value == "gp_migrations" %}
        ${count_eor_contracts_gp_migrated}
      {% elsif fact_organization_kpi_selector._parameter_value == "contracts_active" %}
        ${count_contracts_active_dynamic}
      {% elsif fact_organization_kpi_selector._parameter_value == "equities_created" %}
        ${count_equities_created}
      {% elsif fact_organization_kpi_selector._parameter_value == "api_requests" %}
        ${count_api_calls_requested}
      {% elsif fact_organization_kpi_selector._parameter_value == "enagge_plugins_active" %}
        ${count_enage_plugins_active_dynamic}
      {% else %}
        ${sum_revenue_usd}
      {% endif %} ;;
  }

#}







##################
#----Period over Period Parameter ----#
##################
#{

  dimension: created_month_of_quarter_advanced {
    label: "Month of Quarter"
    group_label: "Date Dimensions"
    type: number
    sql:
      case
        when ${date_month_num} IN (1,4,7,10) THEN 1
        when ${date_month_num} IN (2,5,8,11) THEN 2
        else 3
      end
    ;;
  }

  dimension_group: selected_reference_date {
    type: time
    timeframes: [raw,hour,date,week,month,month_name,month_num,year,hour_of_day,day_of_week_index,day_of_month,day_of_year]
    sql: {% date_start parameters.select_reference_date_advanced %} ;;
  }

  dimension: selected_reference_date_month_of_quarter_advanced {
    type: number
    hidden: yes
    sql:
      CASE
        WHEN ${selected_reference_date_month_num} IN (1,4,7,10) THEN 1
        WHEN ${selected_reference_date_month_num} IN (2,5,8,11) THEN 2
        ELSE 3
      END
    ;;
  }

  dimension: is_to_date_advanced {
    hidden: yes
    type: yesno
    sql:
      {% if parameters.select_timeframe_advanced._parameter_value == 'ytd' %}true
      {% else %}
        {% if parameters.apply_to_date_filter_advanced._parameter_value == 'true' %}
          {% if parameters.select_timeframe_advanced._parameter_value == 'week' %}
            ${date_day_of_week_index} <= ${selected_reference_date_day_of_week_index}
          {% elsif parameters.select_timeframe_advanced._parameter_value == 'day' %}
            ${date_hour_of_day} <= ${selected_reference_date_hour_of_day}
          {% elsif parameters.select_timeframe_advanced._parameter_value == 'quarter' %}
            ${created_month_of_quarter_advanced} <= ${selected_reference_date_month_of_quarter_advanced}
          {% elsif parameters.select_timeframe_advanced._parameter_value == 'year' %}
            ${date_day_of_year} <= ${selected_reference_date_day_of_year}
          {% else %}
            ${date_day_of_month} <= ${selected_reference_date_day_of_month}
          {% endif %}
        {% else %} true
        {% endif %}
      {% endif %}
    ;;
  }

  dimension: selected_dynamic_timeframe_advanced  {
    label_from_parameter: parameters.select_timeframe_advanced
    type: string
    hidden: yes
    sql:
      {% if parameters.select_timeframe_advanced._parameter_value == 'day' %}
        ${date_date}
      {% elsif parameters.select_timeframe_advanced._parameter_value == 'week' %}
        ${date_week}
      {% elsif parameters.select_timeframe_advanced._parameter_value == 'year' %}
        ${date_year}
      {% elsif parameters.select_timeframe_advanced._parameter_value == 'quarter' %}
        ${date_quarter}
      {% elsif parameters.select_timeframe_advanced._parameter_value == 'ytd' %}
        CONCAT('YTD (',${date_year},'-',${parameters.selected_reference_date_default_today_advanced_month_num},'-',${parameters.selected_reference_date_default_today_advanced_day_of_month},')')
      {% else %}
        ${date_month}
      {% endif %}
    ;;
  }

  dimension: selected_dynamic_day_of_advanced  {
    group_label: "Date Dimensions Dynamic"
    label: "{%
    if parameters.select_timeframe_advanced._is_filtered and parameters.select_timeframe_advanced._parameter_value == 'month' %}Day of Month{%
    elsif parameters.select_timeframe_advanced._is_filtered and parameters.select_timeframe_advanced._parameter_value == 'week' %}Day of Week{%
    elsif parameters.select_timeframe_advanced._is_filtered and parameters.select_timeframe_advanced._parameter_value == 'day' %}Hour of Day{%
    elsif parameters.select_timeframe_advanced._is_filtered and parameters.select_timeframe_advanced._parameter_value == 'year' %}Months{%
    elsif parameters.select_timeframe_advanced._is_filtered and parameters.select_timeframe_advanced._parameter_value == 'quarter' %}Month of Quarter{%
    elsif parameters.select_timeframe_advanced._is_filtered and parameters.select_timeframe_advanced._parameter_value == 'ytd' %}Day of Year{%
    else %}Selected Dynamic Timeframe Granularity{%
    endif %}"
    order_by_field: fact_organization_daily.selected_dynamic_day_of_sort_advanced
    type: string
    sql:
    {% if parameters.select_timeframe_advanced._parameter_value == 'day' %}
      ${date_hour_of_day}
    {% elsif parameters.select_timeframe_advanced._parameter_value == 'week' %}
      ${date_day_of_week}
    {% elsif parameters.select_timeframe_advanced._parameter_value == 'year' %}
      ${date_month_name}
    {% elsif parameters.select_timeframe_advanced._parameter_value == 'quarter' %}
      ${created_month_of_quarter_advanced}
      {% elsif parameters.select_timeframe_advanced._parameter_value == 'ytd' %}
      ${date_day_of_year}
    {% else %}
      ${date_day_of_month}
    {% endif %}
    ;;
  }

  dimension: selected_dynamic_day_of_sort_advanced  {
    hidden: yes
    label_from_parameter: parameters.select_timeframe_advanced
    type: number
    sql:
    {% if parameters.select_timeframe_advanced._parameter_value == 'day' %}
      ${date_hour_of_day}
    {% elsif parameters.select_timeframe_advanced._parameter_value == 'week' %}
      ${date_day_of_week_index}
    {% elsif parameters.select_timeframe_advanced._parameter_value == 'year' %}
      ${date_month_num}
    {% elsif parameters.select_timeframe_advanced._parameter_value == 'quarter' %}
      ${created_month_of_quarter_advanced}
    {% elsif parameters.select_timeframe_advanced._parameter_value == 'ytd' %}
      ${date_day_of_year}
    {% else %}
      ${date_day_of_month}
    {% endif %}
    ;;
  }


  #####  CURRENT/REFERENCE [Timeframe] VS PREVIOUS [Timeframe]

  dimension: current_vs_previous_period_advanced {
    group_label: "Date Dimensions Dynamic"
    label: "Current vs Previous Period"
    description: "Use this dimension along with \"Select Timeframe\", \"Select Reference Date\", \"To Date\" and \"Select Comparison\" filters"
    type: string
    sql:
      {% if parameters.select_timeframe_advanced._parameter_value == "ytd" %}
        case
          when ${date_date} BETWEEN date_trunc(year, ${parameters.selected_reference_date_default_today_advanced_raw}) and ${parameters.selected_reference_date_default_today_advanced_date}
            then ${selected_dynamic_timeframe_advanced}
          when ${date_date} BETWEEN date_trunc(year, dateadd(year, -1,${parameters.selected_reference_date_default_today_advanced_raw})) and dateadd(year, -1, ${parameters.selected_reference_date_default_today_advanced_date})
            then ${selected_dynamic_timeframe_advanced}
          else null
        end
      {% else %}
        {% if parameters.select_comparison._parameter_value == "year" %}
          case
            when date_trunc({% parameter parameters.select_timeframe_advanced %}, ${date_raw}) = date_trunc({% parameter parameters.select_timeframe_advanced %}, ${parameters.selected_reference_date_default_today_advanced_raw})
              then ${selected_dynamic_timeframe_advanced}
            when date_trunc({% parameter parameters.select_timeframe_advanced %}, ${date_raw}) = date_trunc({% parameter parameters.select_timeframe_advanced %}, dateadd(year, -1, ${parameters.selected_reference_date_default_today_advanced_raw}))
              then ${selected_dynamic_timeframe_advanced}
          end
        {% elsif parameters.select_comparison._parameter_value == "period" %}
          case
            when date_trunc({% parameter parameters.select_timeframe_advanced %}, ${date_raw}) = date_trunc({% parameter parameters.select_timeframe_advanced %}, ${parameters.selected_reference_date_default_today_advanced_raw})
              then ${selected_dynamic_timeframe_advanced}
            when date_trunc({% parameter parameters.select_timeframe_advanced %}, ${date_raw}) = date_trunc({% parameter parameters.select_timeframe_advanced %}, dateadd({% parameter parameters.select_timeframe_advanced %}, -1, ${parameters.selected_reference_date_default_today_advanced_raw}))
              then ${selected_dynamic_timeframe_advanced}
          end
        {% endif %}
      {% endif %}
      ;;
  }


  dimension: current_vs_previous_period_hidden_advanced {
    label: "Current vs Previous Period (Hidden - for measure only)"
    hidden: yes
    description: "Hide this measure so that it doesn't appear in the field picket and use it to filter measures (since the values are static)"
    type: string
    sql:
      {% if parameters.select_timeframe_advanced._parameter_value == "ytd" %}
        case
          when ${date_raw} BETWEEN date_trunc(year, ${parameters.selected_reference_date_default_today_advanced_raw}) and ${parameters.selected_reference_date_default_today_advanced_raw}
            then 'reference'
          when ${date_raw} BETWEEN date_trunc(year, dateadd(year, -1, ${parameters.selected_reference_date_default_today_advanced_raw})) and dateadd(year, -1, ${parameters.selected_reference_date_default_today_advanced_date})
            then 'comparison'
          else null
        end
      {% else %}
        {% if parameters.select_comparison._parameter_value == "year" %}
          case
            when date_trunc({% parameter parameters.select_timeframe_advanced %}, ${date_raw}) = date_trunc({% parameter parameters.select_timeframe_advanced %}, ${parameters.selected_reference_date_default_today_advanced_raw})
              then 'reference'
            when date_trunc({% parameter parameters.select_timeframe_advanced %}, ${date_raw}) = date_trunc({% parameter parameters.select_timeframe_advanced %}, dateadd(year, -1, ${parameters.selected_reference_date_default_today_advanced_raw}))
              then 'comparison'
          end
        {% elsif parameters.select_comparison._parameter_value == "period" %}
          case
            when date_trunc({% parameter parameters.select_timeframe_advanced %}, ${date_raw}) = date_trunc({% parameter parameters.select_timeframe_advanced %}, ${parameters.selected_reference_date_default_today_advanced_raw})
              then 'reference'
            when date_trunc({% parameter parameters.select_timeframe_advanced %}, ${date_raw}) = date_trunc({% parameter parameters.select_timeframe_advanced %}, dateadd({% parameter parameters.select_timeframe_advanced %}, -1, ${parameters.selected_reference_date_default_today_advanced_raw}))
              then 'comparison'
          end
        {% endif %}
      {% endif %}
    ;;
  }

#}

}
