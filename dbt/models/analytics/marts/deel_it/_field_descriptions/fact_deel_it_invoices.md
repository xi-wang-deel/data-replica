{% docs fact_deel_it_invoices__amount_paid %}
Amount paid by the customer. If they make multiple payments this values gets updated after each payment. total_price_amount - amount_paid gives the ourstanding accounts receivable.
{% enddocs %}

{% docs fact_deel_it_invoices__billing_entity_id %}
UUID for the legal entity being invoiced.
{% enddocs %}

{% docs fact_deel_it_invoices__hofy_subsidiary_id %}
UUID for the hofy subsidiary making the invoice
{% enddocs %}

{% docs fact_deel_it_invoices__id %}
Primary key for the invoice.
{% enddocs %}

{% docs fact_deel_it_invoices__organization_id %}
UUID for the customer organization of which the billing entity is a part.
{% enddocs %}

{% docs fact_deel_it_invoices__two_amount_paid %}
Amount paid against the invoice by TWO.
{% enddocs %}

{% docs fact_deel_it_invoices__age_in_days %}
Number of days since the invoice was issued to the customer
{% enddocs %}

{% docs fact_deel_it_invoices__age_in_months %}
Number of integer months since the invoice was issued to the customer
{% enddocs %}

{% docs fact_deel_it_invoices__amount_paid_gbp %}
Amount paid against the invoice in GBP
{% enddocs %}

{% docs fact_deel_it_invoices__billing_entity_country_code %}
Country code for the legal entity being invoiced
{% enddocs %}

{% docs fact_deel_it_invoices__billing_entity_country_name %}
Country name for the legal entity being invoiced
{% enddocs %}

{% docs fact_deel_it_invoices__billing_entity_country_region %}
Region for the legal entity being invoiced
{% enddocs %}

{% docs fact_deel_it_invoices__billing_entity_name %}
Name of the legal entity being invoiced
{% enddocs %}

{% docs fact_deel_it_invoices__count_payment_methods %}
Number of distinct payment methods used
{% enddocs %}

{% docs fact_deel_it_invoices__count_payments %}
Number of distinct payments made against this invoice
{% enddocs %}

{% docs fact_deel_it_invoices__days_overdue %}
Number of days since this invoice was due. Different from age_in_days because most invoices have 30 day payment terms. 0 if paid before overdue.
{% enddocs %}

{% docs fact_deel_it_invoices__days_to_receive_payment %}
Number of days from invoice issue to full payment.
{% enddocs %}

{% docs fact_deel_it_invoices__draft_on %}
Date the invoice was drafted by our system. Invoices are drafted before they are issued, customer doesnt see the invoice till it is issue (see invoice_time or invoice_date)
{% enddocs %}

{% docs fact_deel_it_invoices__exchange_rate_from_local_currency_to_gbp %}
Exchange rate used to convert invoice amount to GBP, used to compare again financial data.
{% enddocs %}

{% docs fact_deel_it_invoices__hofy_or_two_invoice_type %}
Whether the invoice was from Hofy or TWO
{% enddocs %}

{% docs fact_deel_it_invoices__hofy_quarter_name %}
The name of the business quarter when the invoice was issued, used in the visualisation layer
{% enddocs %}

{% docs fact_deel_it_invoices__hofy_quarter_reverse_age_sequence %}
Age of the invoice in quarters based on legacy hofy quarters (which start in feb, offset from normal annual aligned quarters)
{% enddocs %}

{% docs fact_deel_it_invoices__hofy_subsidiary_alias %}
Alias for the Hofy subsidiary
{% enddocs %}

{% docs fact_deel_it_invoices__hofy_subsidiary_name %}
Name of the hofy subsidiary issuing the invoice
{% enddocs %}

{% docs fact_deel_it_invoices__invoice_reference %}
System generated text description shown on the invoice
{% enddocs %}

{% docs fact_deel_it_invoices__invoice_time %}
Date the invoice was issued. Note its a date not a timestamp.
{% enddocs %}

{% docs fact_deel_it_invoices__is_billing_entity_country_core %}
Whether the legal entity being billed is located in a core country
{% enddocs %}

{% docs fact_deel_it_invoices__is_credit_note %}
Whether the invoice is a credit note where we refund money to our customers
{% enddocs %}

{% docs fact_deel_it_invoices__is_two_invoice %}
Whether this is a two invoice
{% enddocs %}

{% docs fact_deel_it_invoices__open_balance %}
Remaining unpaid balance on the invoice, same as total_price_amount - amount_paid
{% enddocs %}

{% docs fact_deel_it_invoices__open_balance_gbp %}
Open balance in GBP
{% enddocs %}

{% docs fact_deel_it_invoices__open_on %}
When the invoice was opened for drafting
{% enddocs %}

{% docs fact_deel_it_invoices__organization_name %}
Name of the customer organization
{% enddocs %}

{% docs fact_deel_it_invoices__overdue_on %}
Date the invoice became overdue, null if never overdue
{% enddocs %}

{% docs fact_deel_it_invoices__paid_on %}
Date the invoice was paid in full
{% enddocs %}

{% docs fact_deel_it_invoices__payment_method %}
Payment method used to pay the invoice
{% enddocs %}

{% docs fact_deel_it_invoices__payment_provider %}
Payment provider used to pay the invoice e.g. stripe
{% enddocs %}

{% docs fact_deel_it_invoices__payment_session_type %}
Stripe specific field, use with caution. Mostly null.
{% enddocs %}

{% docs fact_deel_it_invoices__payment_terms %}
Payment terms for the invoice e.g. pay within X days or Y months
{% enddocs %}

{% docs fact_deel_it_invoices__payment_terms_in_days %}
Payment terms converted into integer days value
{% enddocs %}

{% docs fact_deel_it_invoices__payment_timing %}
Categorisation of payment timing eg on time, 1-7 days late, 8-30 days late. Used for visualisation layer.
{% enddocs %}

{% docs fact_deel_it_invoices__price_currency %}
Currency of the total_price_amount
{% enddocs %}

{% docs fact_deel_it_invoices__processing_payment_on %}
Date when we started processing the payment
{% enddocs %}

{% docs fact_deel_it_invoices__status %}
Overall status of the invoice e.g. paid, open, overdue
{% enddocs %}

{% docs fact_deel_it_invoices__total_price_amount %}
Total price of the invoice
{% enddocs %}

{% docs fact_deel_it_invoices__total_price_amount_gbp %}
Total price amount in GBP
{% enddocs %}

{% docs fact_deel_it_invoices__two_amount_paid_gbp %}
TWO amount paid in GBP
{% enddocs %}

{% docs fact_deel_it_invoices__two_invoice_type %}
Two invoice type, whether it was recourse or non recourse
{% enddocs %}

{% docs fact_deel_it_invoices__two_non_recourse_amount %}
Total amount of non recoursable two invoiced
{% enddocs %}

{% docs fact_deel_it_invoices__two_payment_reference %}
System generated string to give more info on two payments
{% enddocs %}

{% docs fact_deel_it_invoices__two_recourse_amount %}
Total amount invoiced to TWO
{% enddocs %}

{% docs fact_deel_it_invoices__voided_on %}
Date the invoice was voided, null if not voided
{% enddocs %}

{% docs fact_deel_it_invoices__was_paid_late %}
Whether the invoice was paid late
{% enddocs %}

{% docs fact_deel_it_invoices__due_date %}
Date the invoice was due
{% enddocs %}

{% docs fact_deel_it_invoices__hofy_quarter_start_date %}
Date of the start of the hofy quarter in which this invoice was issued
{% enddocs %}

