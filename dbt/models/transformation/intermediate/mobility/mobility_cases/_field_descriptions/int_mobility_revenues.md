# int_mobility_revenues

{% docs int_mobility_revenues__case_id %}
Case attached to the revenue item.
{% enddocs %}

{% docs int_mobility_revenues__contract_id %}
Numerical contract ID from Deel platform. Unique identifier of the contract and FK to other tables.
{% enddocs %}

{% docs int_mobility_revenues__invoice_id %}
Identifier of the payment statement/parent invoice that is the source of this revenue.
{% enddocs %}

{% docs int_mobility_revenues__line_item_id %}
Always null once this revenue stream uses the invoice itself as a source and not the invoice line item.
{% enddocs %}

{% docs int_mobility_revenues__organization_id %}
Related ID to the organization table. Unique identifier of an organization.
{% enddocs %}

{% docs int_mobility_revenues__profile_id %}
Profile ID associated with the revenue. This is likely linked to the user or entity generating the revenue.
{% enddocs %}

{% docs int_mobility_revenues__report_id %}
Identifier for the report associated with the revenue. This could be an hourly or service report.
{% enddocs %}

{% docs int_mobility_revenues__revenue_stream_id %}
Identifier of a revenue stream.
{% enddocs %}

{% docs int_mobility_revenues__transaction_id %}
Transaction identifier coming from the payment statement/child invoices.
{% enddocs %}

{% docs int_mobility_revenues__amount_charged_lc %}
Amount charged in the local currency for mobility, including the government fees.
{% enddocs %}

{% docs int_mobility_revenues__amount_charged_usd %}
Amount charged in USD for mobility, including the government fees.
{% enddocs %}

{% docs int_mobility_revenues__case_status %}
Status of the case ID.
{% enddocs %}

{% docs int_mobility_revenues__case_type_name %}
Name of the case type.
{% enddocs %}

{% docs int_mobility_revenues__contract_type %}
Type of contract (pay-as-you-go tasks, time-based, etc.). This type includes all types of contracts (agreements, MSAs, etc.) that exist in the contract table.
{% enddocs %}

{% docs int_mobility_revenues__contract_type_main %}
Main contract type:
1. IC: Pay-as-you-go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO
6. CMOD
{% enddocs %}

{% docs int_mobility_revenues__currency %}
Currency from the transaction linked to the invoice of this revenue.
{% enddocs %}

{% docs int_mobility_revenues__employment_country %}
Country of the employment of the contract. Only valid for EORs.
{% enddocs %}

{% docs int_mobility_revenues__fx_rate %}
FX Rate from the invoice ID. If we don't have the FX rate coming from the invoice, we get it from Forex.
{% enddocs %}

{% docs int_mobility_revenues__invoice_status %}
Invoice status from the payment statement/parent invoice ID. We recognize this revenue stream by the statuses: processing, paid, and refunded.
{% enddocs %}

{% docs int_mobility_revenues__is_revenue_without_contract %}
Indicates whether the revenue is associated with a contract. Derived as `true` if `contract_id` is null, otherwise `false`.
{% enddocs %}

{% docs int_mobility_revenues__line_item_type %}
Always null once this revenue stream uses the invoice itself as a source and not the invoice line item.
{% enddocs %}

{% docs int_mobility_revenues__mobility_type %}
Type of mobility associated with the revenue. This could be derived from the `case_type_name` or other attributes.
{% enddocs %}

{% docs int_mobility_revenues__payment_method %}
Payment method from the invoice linked to this revenue.
{% enddocs %}

{% docs int_mobility_revenues__process_status %}
Process status linked to the visa.
{% enddocs %}

{% docs int_mobility_revenues__report_type %}
Hourly/Service report type describing the source of the charge.
{% enddocs %}

{% docs int_mobility_revenues__revenue_date_ts %}
Timestamp of the revenue date. This is likely derived from the `revenue_date` field.
{% enddocs %}

{% docs int_mobility_revenues__revenue_in_local_currency %}
Amount in the original currency coming from the transaction that is the source of this revenue.
{% enddocs %}

{% docs int_mobility_revenues__revenue_in_usd %}
Amount coming from the transaction that is the source of this revenue converted to USD.
{% enddocs %}

{% docs int_mobility_revenues__standalone_eor_revenue %}
Indicates whether the revenue is standalone or associated with an EOR (Employer of Record). Derived as:
- `eor` if `case_type_name` contains "eor" or `contract_type_main` is "eor".
- `standalone` otherwise.
{% enddocs %}

{% docs int_mobility_revenues__visa_type %}
Type of the visa mobility.
{% enddocs %}

{% docs int_mobility_revenues__invoice_issued_date %}
Date when the invoice associated with the revenue was issued.
{% enddocs %}

{% docs int_mobility_revenues__revenue_date %}
Payment date of the invoice that produces this revenue.
{% enddocs %}

{% docs int_mobility_revenues__sales_revenue_date %}
Payment date of the invoice that produces this revenue.
{% enddocs %}