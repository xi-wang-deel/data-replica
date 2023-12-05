
# int_organization_contracts_daily

{% docs int_organization_contracts_daily__contracts_active %}
Total number of contracts active for an organization on a given day
{% enddocs %}

{% docs int_organization_contracts_daily__eor_contracts_active %}
Number of EOR contracts active for an organization on a given day
{% enddocs %}

{% docs int_organization_contracts_daily__milestone_contracts_active %}
Number of Milestone contracts active for an organization on a given day
{% enddocs %}

{% docs int_organization_contracts_daily__fixed_contracts_active %}
Number of Fixed IC contracts active for an organization on a given day
{% enddocs %}

{% docs int_organization_contracts_daily__payg_contracts_active %}
Number of Payg contracts active for an organization on a given day
{% enddocs %}

{% docs int_organization_contracts_daily__shielded_contracts_active %}
Number of Shielded contracts active for an organization on a given day
{% enddocs %}

{% docs int_organization_contracts_daily__hris_contracts_active %}
Number of HRIS contracts active for an organization on a given day
{% enddocs %}

{% docs int_organization_contracts_daily__gp_contracts_active %}
Number of GP contracts active for an organization on a given day
{% enddocs %}

{% docs int_organization_contracts_daily__peo_contracts_active %}
Number of PEO contracts active for an organization on a given day
{% enddocs %}

{% docs int_organization_contracts_daily__terminations_executed %}
Number of contract terminations (completed) for an organization on a given day. This included both IC and EOR terminations.
{% enddocs %}

{% docs int_organization_contracts_daily__terminations_addressable_executed %}
Number of terminations completed on a given day, and having a value of TRUE for is_addressable
{% enddocs %}

{% docs int_organization_contracts_daily__eor_contracts_gp_migrated %}
Number of EOR contracts migrated to GP for an organization on a given day, we utilize the migration date to capture this activity
{% enddocs %}

{% docs int_organization_contracts_daily__benefits_active %}
Number of contracts with an active Benefits Add-on for an organization on a given day
{% enddocs %}

{% docs int_organization_contracts_daily__shield_active %}
Number of contracts with an active Shield Add-on for an organization on a given day
{% enddocs %}

{% docs int_organization_contracts_daily__hofy_active %}
Number of contracts with an active Hofy Add-on for an organization on a given day
{% enddocs %}

{% docs int_organization_contracts_daily__wework_active %}
Number of contracts with an active WeWork Add-on for an organization on a given day
{% enddocs %}

{% docs int_organization_contracts_daily__nda_active %}
Number of contracts with an active NDA Add-on for an organization on a given day
{% enddocs %}

{% docs int_organization_contracts_daily__background_check_active %}
Number of contracts with an active Background Checks Add-on for an organization on a given day
{% enddocs %}




# int_organization_payments_daily

{% docs int_organization_payments_daily__deel_cards_active %}
{% enddocs %}

{% docs int_organization_payments_daily__deel_advances_used %}
{% enddocs %}




# int_organization_zd_tickets_daily

{% docs int_organization_zd_tickets_daily__tickets_created %}
Number of Zendesk tickets created for an organization on a given day
{% enddocs %}



# int_organization_csat_daily

{% docs int_organization_csat_daily__reviews_submitted %}
Total number of CSAT reviews recorded for an organization on a given day
{% enddocs %}

{% docs int_organization_csat_daily__good_reviews_submitted %}
Number of Good CSAT reviews recorded for an organization on a given day
{% enddocs %}

{% docs int_organization_csat_daily__bad_reviews_submitted %}
Number of Bad CSAT reviews recorded for an organization on a given day
{% enddocs %}

{% docs int_organization_csat_daily__neutral_reviews_submitted %}
Number of Nuetral CSAT reviews recorded for an organization on a given day
{% enddocs %}



# int_organization_invoices_paid_daily

{% docs int_organization_invoices_paid_daily__invoices_paid %}
Total number of invoices paid for an organization on a given day
{% enddocs %}

{% docs int_organization_invoices_paid_daily__contractor_invoices_paid %}
Number of Contractor invoices paid for an organization on a given day
{% enddocs %}

{% docs int_organization_invoices_paid_daily__contractor_amount_usd_paid %}
Amount paid on Contractor invoices for an organization on a given day (in usd)
{% enddocs %}

{% docs int_organization_invoices_paid_daily__contractor_fx_invoices_paid %}
Number of Contractor FX invoices paid for an organization on a given day
{% enddocs %}

{% docs int_organization_invoices_paid_daily__contractor_fx_amount_usd_paid %}
Amount paid on Contractor FX invoices for an organization on a given day (in usd)
{% enddocs %}

{% docs int_organization_invoices_paid_daily__deel_invoices_paid %}
Number of Deel invoices paid for an organization on a given day
{% enddocs %}

{% docs int_organization_invoices_paid_daily__deel_amount_usd_paid %}
Amount paid on Deel invoices for an organization on a given day (in usd)
{% enddocs %}

{% docs int_organization_invoices_paid_daily__deel_fx_invoices_paid %}
Number of Deel FX paid for an organization on a given day
{% enddocs %}

{% docs int_organization_invoices_paid_daily__deel_fx_amount_usd_paid %}
Amount paid on Deel FX invoices for an organization on a given day (in usd)
{% enddocs %}

{% docs int_organization_invoices_paid_daily__mass_pay_invoices_paid %}
Number of Mass Pay invoices paid for an organization on a given day
{% enddocs %}

{% docs int_organization_invoices_paid_daily__mass_pay_amount_usd_paid %}
Amount paid on Mass Pay invoices for an organization on a given day (in usd)
{% enddocs %}

{% docs int_organization_invoices_paid_daily__mass_pay_fx_invoices_paid %}
Number of Mass Pay FX invoices paid for an organization on a given day
{% enddocs %}

{% docs int_organization_invoices_paid_daily__mass_pay_fx_amount_usd_paid %}
Amount paid on Mass Pay FX invoices for an organization on a given day (in usd)
{% enddocs %}






# int_organization_gmv_daily

{% docs int_organization_gmv_daily__gmv_amount_usd %}
Total amount (USD) of Gross Merchandise Value for an organization in a given day, considering invoices that are paid, processing, pending, and open
{% enddocs %}

{% docs int_organization_gmv_daily__gmv_paid_amount_usd %}
Total amount (USD) of Gross Merchandise Value for an organization in a given day, considering invoices that are paid only
{% enddocs %}

{% docs int_organization_gmv_daily__gmv_processing_amount_usd %}
Total amount (USD) of Gross Merchandise Value for an organization in a given day, considering invoices that are processing only
{% enddocs %}

{% docs int_organization_gmv_daily__gmv_pending_amount_usd %}
Total amount (USD) of Gross Merchandise Value for an organization in a given day, considering invoices that are pending only
{% enddocs %}

{% docs int_organization_gmv_daily__gmv_open_amount_usd %}
Total amount (USD) of Gross Merchandise Value for an organization in a given day, considering invoices that are open only
{% enddocs %}

gmv_amount_usd
gmv_paid_amount_usd
gmv_processing_amount_usd
gmv_pending_amount_usd
gmv_open_amount_usd

  measure: gmv_amount_usd {
    group_label: "GMV Measures"
    value_format_name: currency_value_format
    type: sum
    sql: ${TABLE}.gmv_amount_usd ;;
    description: "Sum of the amount (USD) of Gross Merchandise Value for an organization in a given day, considering invoices that are paid, processing, pending, and open"
  }

  measure: gmv_paid_amount_usd {
    group_label: "GMV Measures"
    value_format_name: currency_value_format
    type: sum
    sql: ${TABLE}.gmv_paid_amount_usd ;;
    description: "Sum of the amount (USD) of Gross Merchandise Value for an organization in a given day, considering invoices that are paid only"
  }

  measure: gmv_processing_amount_usd {
    group_label: "GMV Measures"
    value_format_name: currency_value_format
    type: sum
    sql: ${TABLE}.gmv_processing_amount_usd ;;
    description: "Sum of the amount (USD) of Gross Merchandise Value for an organization in a given day, considering invoices that are processing only"
  }

  measure: gmv_pending_amount_usd {
    group_label: "GMV Measures"
    value_format_name: currency_value_format
    type: sum
    sql: ${TABLE}.gmv_pending_amount_usd ;;
    description: "Sum of the amount (USD) of Gross Merchandise Value for an organization in a given day, considering invoices that are pending only"
  }

  measure: gmv_open_amount_usd {
    group_label: "GMV Measures"
    value_format_name: currency_value_format
    type: sum
    sql: ${TABLE}.gmv_open_amount_usd ;;
    description: "Sum of the amount (USD) of Gross Merchandise Value for an organization in a given day, considering invoices that are open only"
  }

# int_organization_revenue_daily

{% docs int_organization_revenue_daily__revenue_usd %}
Total revenue recognized for an organization on a given day
{% enddocs %}

{% docs int_organization_revenue_daily__mrr_usd %}
Total MRR recognized for an organization on a given day, revenue where is_mrr = true
{% enddocs %}

{% docs int_organization_revenue_daily__arr_usd %}
Total ARR recognized for an organization on a given day, revenue where is_arr = true and multiplied by 12
{% enddocs %}

{% docs int_organization_revenue_daily__eor_revenue_usd %}
Revenue recognized under revenue category 'EOR' for an organization on a given day
{% enddocs %}

{% docs int_organization_revenue_daily__contractor_revenue_usd %}
Revenue recognized under revenue category 'Contractor fees' for an organization on a given day
{% enddocs %}

{% docs int_organization_revenue_daily__shield_revenue_usd %}
Revenue recognized under revenue category 'Deel shield' for an organization on a given day
{% enddocs %}

{% docs int_organization_revenue_daily__equipment_revenue_usd %}
Revenue recognized under revenue category 'Equipment' for an organization on a given day
{% enddocs %}

{% docs int_organization_revenue_daily__dpa_revenue_usd %}
Revenue recognized under revenue category 'DPA Agreement' for an organization on a given day
{% enddocs %}

{% docs int_organization_revenue_daily__premium_revenue_usd %}
Revenue recognized under revenue category 'Premium' for an organization on a given day
{% enddocs %}

{% docs int_organization_revenue_daily__other_revenue_usd %}
Revenue recognized, outside of the following categories ('EOR', 'Contractor fees', 'Deel shield', 'Equipment', 'DPA Agreement', 'Premium'), for an organization on a given day
{% enddocs %}

{% docs int_organization_revenue_daily__eor_mrr_usd %}
MRR recognized under revenue category 'EOR' for an organization on a given day
{% enddocs %}

{% docs int_organization_revenue_daily__contractor_mrr_usd %}
MRR recognized under revenue category 'Contractor fees' for an organization on a given day
{% enddocs %}

{% docs int_organization_revenue_daily__shield_mrr_usd %}
MRR recognized under revenue category 'Deel shield' for an organization on a given day
{% enddocs %}

{% docs int_organization_revenue_daily__other_mrr_usd %}
MRR recognized, outside of the following categories ('EOR', 'Contractor fees', 'Deel shield'), for an organization on a given day
{% enddocs %}

{% docs int_organization_revenue_daily__eor_arr_usd %}
ARR recognized under revenue category 'EOR' for an organization on a given day
{% enddocs %}

{% docs int_organization_revenue_daily__contractor_arr_usd %}
ARR recognized under revenue category 'Contractor fees' for an organization on a given day
{% enddocs %}

{% docs int_organization_revenue_daily__shield_arr_usd %}
ARR recognized under revenue category 'Deel shield' for an organization on a given day
{% enddocs %}

{% docs int_organization_revenue_daily__other_arr_usd %}
ARR recognized, outside of the following categories ('EOR', 'Contractor fees', 'Deel shield'), for an organization on a given day
{% enddocs %}

# int_organization_engage_daily

{% docs int_organization_engage_daily__engage_plugins_active %}
Number of Deel Engage Plugins active
{% enddocs %}

# int_organization_equities_daily

{% docs int_organization_equities_daily__equities_created %}
Number of Equity records created in the specified period
{% enddocs %}

# int_organization_api_daily

{% docs int_organization_api_daily__api_calls_requested %}
Number of API calls made by an organization on a given day
{% enddocs %}
