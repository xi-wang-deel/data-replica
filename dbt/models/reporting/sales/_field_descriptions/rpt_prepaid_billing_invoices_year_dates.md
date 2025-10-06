# rpt_prepaid_billing_invoices_year_dates

{% docs rpt_prepaid_billing_invoices_year_dates__order_form_year_end_date %}
End date of the billing year. The order of data used is:
1. opportunity_year_dates with a matching parent_opportunity_id and year
2. offset from parent contract's start date (capped at parent_contract_end_date)
3. offset from original contract's start date (capped at original_contract_end_date)
{% enddocs %}

{% docs rpt_prepaid_billing_invoices_year_dates__order_form_year_start_date %}
End date of the billing year. The order of data used is:
1. opportunity_year_dates with a matching parent_opportunity_id and year
2. offset from parent contract's start date
3. offset from original contract's start date
{% enddocs %}

{% docs rpt_prepaid_billing_invoices_year_dates__original_contract_end_date %}
End Date of the original prepaid billing contract associated with the billing period and invoice.
{% enddocs %}

{% docs rpt_prepaid_billing_invoices_year_dates__original_contract_start_date %}
Start Date of the original prepaid billing contract associated with the billing period and invoice.
{% enddocs %}

{% docs rpt_prepaid_billing_invoices_year_dates__parent_contract_end_date %}
End Date of the parent prepaid billing contract associated with the parent opportunity_id.
{% enddocs %}

{% docs rpt_prepaid_billing_invoices_year_dates__parent_contract_start_date %}
Start Date of the parent prepaid billing contract associated with the parent opportunity_id.
{% enddocs %}