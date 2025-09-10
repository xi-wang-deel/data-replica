# fact_deel_it_invoice_entries

{% docs fact_deel_it_invoice_entries__billing_entity_id %}
UUID for the legal entity buying the contract
{% enddocs %}

{% docs fact_deel_it_invoice_entries__contract_addon_id %}
Foreign Key for the contract addon if applicable
{% enddocs %}

{% docs fact_deel_it_invoice_entries__contract_id %}
Foreign Key for the contract if applicable
{% enddocs %}

{% docs fact_deel_it_invoice_entries__hofy_subsidiary_id %}
UUID for the hofy subsidiary that is making the sales
{% enddocs %}

{% docs fact_deel_it_invoice_entries__id %}
Primary key
{% enddocs %}

{% docs fact_deel_it_invoice_entries__invoice_id %}
Foreign key for the invoice of which this is a line item
{% enddocs %}

{% docs fact_deel_it_invoice_entries__order_id %}
ID for the order which resulted in this line item, if applicable
{% enddocs %}

{% docs fact_deel_it_invoice_entries__organization_id %}
Customer organization making the purchase
{% enddocs %}

{% docs fact_deel_it_invoice_entries__purchase_contract_id %}
Foreign key for the purchase contract if applicable
{% enddocs %}

{% docs fact_deel_it_invoice_entries__rental_contract_id %}
Foreign key for the purchase contract if applicable
{% enddocs %}

{% docs fact_deel_it_invoice_entries__repayment_plan_id %}
Foreign key to a payment plan
{% enddocs %}

{% docs fact_deel_it_invoice_entries__billing_entity_address_state %}
US state in which the legal entity being invoiced is based
{% enddocs %}

{% docs fact_deel_it_invoice_entries__billing_entity_country_code %}
Country code in which the legal entity being invoiced is based
{% enddocs %}

{% docs fact_deel_it_invoice_entries__billing_entity_country_name %}
Country name in which the legal entity being invoiced is based
{% enddocs %}

{% docs fact_deel_it_invoice_entries__billing_entity_country_region %}
Region in which the legal entity being invoiced is based
{% enddocs %}

{% docs fact_deel_it_invoice_entries__billing_entity_name %}
Name of the legal entity being invoiced
{% enddocs %}

{% docs fact_deel_it_invoice_entries__company_size_segment %}
Banded size segment of the customer org 1-51, 50-200, 201-1000 etc
{% enddocs %}

{% docs fact_deel_it_invoice_entries__end_user_address_state %}
US state of end user for the invoiced service / equipment
{% enddocs %}

{% docs fact_deel_it_invoice_entries__end_user_country_code %}
Country code of end user for the invoiced service / equipment
{% enddocs %}

{% docs fact_deel_it_invoice_entries__end_user_country_name %}
Country name of end user for the invoiced service / equipment
{% enddocs %}

{% docs fact_deel_it_invoice_entries__end_user_country_region %}
Region of end user for the invoiced service / equipment
{% enddocs %}

{% docs fact_deel_it_invoice_entries__exchange_rate_from_local_currency_to_eur %}
Exchange rate user to convert invoiced amount into EUR, surfaced so we can compare with financial system
{% enddocs %}

{% docs fact_deel_it_invoice_entries__exchange_rate_from_local_currency_to_gbp %}
Exchange rate user to convert invoiced amount into GBP, surfaced so we can compare with financial system
{% enddocs %}

{% docs fact_deel_it_invoice_entries__exchange_rate_from_local_currency_to_usd %}
Exchange rate user to convert invoiced amount into USD, surfaced so we can compare with financial system
{% enddocs %}

{% docs fact_deel_it_invoice_entries__hofy_subsidiary_name %}
Name of the hofy subsidiary providing the service / equipment
{% enddocs %}

{% docs fact_deel_it_invoice_entries__invoice_description %}
Free text description of the invoice
{% enddocs %}

{% docs fact_deel_it_invoice_entries__invoice_entry_type %}
The category of the invoice entry e.g. rental, purchase, service, warranty. These can be mapped to Deel revenue streams, see seed files.
{% enddocs %}

{% docs fact_deel_it_invoice_entries__invoice_reference %}
System generated description of the line item
{% enddocs %}

{% docs fact_deel_it_invoice_entries__invoice_status %}
Overall status of the invoice (paid, open, overdue ...)
{% enddocs %}

{% docs fact_deel_it_invoice_entries__invoice_time %}
When the invoice was issued. Its actually a date but the field name is baked in everywhere so we stick with this name.
{% enddocs %}

{% docs fact_deel_it_invoice_entries__invoice_two_funding_status %}
If the invoice is TWO funded, what is the two status.
{% enddocs %}

{% docs fact_deel_it_invoice_entries__is_billing_entity_country_core %}
Whether the legal entity buying the service / equipment is in a core country
{% enddocs %}

{% docs fact_deel_it_invoice_entries__is_end_user_country_core %}
Whether the end user of the service / equipment is based in a core country
{% enddocs %}

{% docs fact_deel_it_invoice_entries__is_invoiced %}
Whether this line item has been invoiced yet. We create the line items in the table BEFORE we issue the invoice to the customer.
{% enddocs %}

{% docs fact_deel_it_invoice_entries__is_two_invoice %}
Whether this invoice is for TWO or not.
{% enddocs %}

{% docs fact_deel_it_invoice_entries__new_revenue_type %}
Whether the invoice item is for new or recurring revenue. New revenue is that generated by organizations within their first 3 months on the platform.
{% enddocs %}

{% docs fact_deel_it_invoice_entries__organization_name %}
Name of the organization buying the services / equipment
{% enddocs %}

{% docs fact_deel_it_invoice_entries__payment_method %}
Method used to pay the invoice e.g. card, debit, bank_transfer
{% enddocs %}

{% docs fact_deel_it_invoice_entries__payment_provider %}
Payment provider company used by the customer
{% enddocs %}

{% docs fact_deel_it_invoice_entries__payment_schema %}
Payment schema for the invoiced service e.g. upfront, annual, monthly
{% enddocs %}

{% docs fact_deel_it_invoice_entries__payment_session_type %}
Stripe specific context and sparsely filled, not for use outside finance eng team
{% enddocs %}

{% docs fact_deel_it_invoice_entries__price_amount %}
Final price charged to the customer for this invoice line item exc sales tax
{% enddocs %}

{% docs fact_deel_it_invoice_entries__price_currency %}
Currency for price amount
{% enddocs %}

{% docs fact_deel_it_invoice_entries__quantity %}
Usually 1, this is the quantity of items being invoiced for. E.g. SaaS license we say how many seats here.
{% enddocs %}

{% docs fact_deel_it_invoice_entries__repayment_plan_type %}
Type of repayment plan
{% enddocs %}

{% docs fact_deel_it_invoice_entries__revenue %}
Revenue realised from this invoice entry
{% enddocs %}

{% docs fact_deel_it_invoice_entries__revenue_eur %}
Revenue realised from this invoice entry in EUR
{% enddocs %}

{% docs fact_deel_it_invoice_entries__revenue_gbp %}
Revenue realised from this invoice entry in GBP
{% enddocs %}

{% docs fact_deel_it_invoice_entries__revenue_usd %}
Revenue realised from this invoice entry in USD
{% enddocs %}

{% docs fact_deel_it_invoice_entries__revenue_date %}
Date on which revenue is recognized for this invoice entry
{% enddocs %}

{% docs fact_deel_it_invoice_entries__tax_amount %}
Amount of tax charged for this line item. Same currency as price_currency.
{% enddocs %}

{% docs fact_deel_it_invoice_entries__tax_code %}
Tax code where applicable.
{% enddocs %}

{% docs fact_deel_it_invoice_entries__tax_rate %}
Percentage tax rate used to calculate the tax_amount
{% enddocs %}

{% docs fact_deel_it_invoice_entries__tax_vat_code %}
Tax code for VAT where applicable
{% enddocs %}

{% docs fact_deel_it_invoice_entries__vat_number %}
VAT number where applicable
{% enddocs %}

{% docs fact_deel_it_invoice_entries__created_at %}
When the invoice entry was created by the system. Not to be confused with invoice_time which is when we actually invoice the customer.
{% enddocs %}

{% docs fact_deel_it_invoice_entries__exchange_rate_date %}
Date on which the exchange rate was calculated
{% enddocs %}

{% docs fact_deel_it_invoice_entries__invoice_date %}
Date on which the invoice was sent to the customer, same as invoice_time
{% enddocs %}

