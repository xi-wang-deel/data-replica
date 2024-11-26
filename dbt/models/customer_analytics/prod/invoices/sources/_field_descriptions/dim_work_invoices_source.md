 # dim_work_invoices_source

{% docs dim_work_invoices_source__contract_oid %}
References the contract that the invoice has been issued against.  
{% enddocs %}

{% docs dim_work_invoices_source__worker_deel_people_id %}
References the hris profile id for the worker that the invoice was issued for. 
This typically indicates that the invoice is for a specific product / service related to that worker. 
{% enddocs %}

{% docs dim_work_invoices_source__eor_team_id %}
References the EOR team that the invoice is related to within the Deel Platform
{% enddocs %}

{% docs dim_work_invoices_source__invoice_id %}
Primary key for the table, integer
{% enddocs %}

{% docs dim_work_invoices_source__invoice_oid %}
Alphanumeric id, unique identifier for an invoice
{% enddocs %}

{% docs dim_work_invoices_source__is_paid %}
Boolean, indicating whether the invoice is paid
{% enddocs %}

{% docs dim_work_invoices_source__organization_uuid %}
Indicates the organization that an invoice was issued to / from
{% enddocs %}

{% docs dim_work_invoices_source__recipient_legal_entity_id %}
Legal entity id of invoice recipient, public.legalentities.id
{% enddocs %}

{% docs dim_work_invoices_source__root_invoice_id %}
When not null, this is the root invoice when part of a mass-payment invoice.

Typically (most of the time), the root invoice corresponds to what Engineering defines as a parent invoice (i.e. a wrapper invoice for mass payments).
However, the root invoice for child credit note invoices is a refund statement invoice. For analytics purposes, we also consider refund statements to be parent invoices.
Also note, refund statements are only issued for child credit notes when the original invoice was paid by the client (and wasn't credited while in pending status)
{% enddocs %}

{% docs dim_work_invoices_source__sender_legal_entity_id %}
Legal entity id of invoice sender, public.legalentities.id
{% enddocs %}

{% docs dim_work_invoices_source__team_id %}
References public.teams.id
{% enddocs %}

{% docs dim_work_invoices_source__amount_local %}
subTotal + totalTax: sum of the hourly and service report amounts and corresponding line level taxes
{% enddocs %}

{% docs dim_work_invoices_source__amount_usd %}
The sum of the line item amounts and corresponding line level taxes, converted to USD based on internal FX logic
{% enddocs %}


{% docs dim_work_invoices_source__cancellation_reason %}
Reason for invoice cancellation
{% enddocs %}

{% docs dim_work_invoices_source__chargeback_date %}
Date of charge back
{% enddocs %}

{% docs dim_work_invoices_source__currency %}
currency to use for invoice (contract currency)
{% enddocs %}

{% docs dim_work_invoices_source__deel_fee %}
fees to pay to deel (in USD)
{% enddocs %}

{% docs dim_work_invoices_source__description %}
Extra text description to show in list
{% enddocs %}

{% docs dim_work_invoices_source__fee %}
fee related to Invoice->payment_method, setting on pay for invoice (one of Invoice->paymentFees value)
{% enddocs %}

{% docs dim_work_invoices_source__fee_credit_applied %}
Invoice credit applied to the amount (lc)
{% enddocs %}

{% docs dim_work_invoices_source__refund_for %}
This invoice refunds the invoice with the mentioned id
{% enddocs %}

{% docs dim_work_invoices_source__status %}
Original status of the invoice in deel admin, won't match the client platform, so use receivable status for any reporting

invoice status: 
 * cancelled - cancelled invoice
 * credited
 * failed
 * open
 * paid - payment received
 * pending - waiting for payment
 * processed
 * processing
 * preprocessing - in process of payment processing - paid but not yet confirmed, 
 * refunded
 * skipped - we should no longer be seeing skipped statuses. It was a historical workaround that removed the need for clients to pay for invoices, however nowadays for issued invoices, we should always be negating them via issuing credit note instead (moving them to credited status if the invoice has not been paid yet)
{% enddocs %}

{% docs dim_work_invoices_source__type %}
Invoice type
{% enddocs %}

{% docs dim_work_invoices_source__cancelled_date %}
Date when the invoice was cancelled
{% enddocs %}

{% docs dim_work_invoices_source__deleted_date %}
Date when the invoice record was soft-deleted
{% enddocs %}

{% docs dim_work_invoices_source__due_date %}
Date when invoice is due
{% enddocs %}

{% docs dim_work_invoices_source__issued_date %}
Date when the invoice was issued
{% enddocs %}

{% docs dim_work_invoices_source__paid_date %}
Date when client paid
{% enddocs %}

{% docs dim_work_invoices_source___is_record_deleted %}
Indicates whether the record is deleted in ingestion
{% enddocs %}

{% docs dim_work_invoices_source___synced_at %}
Timestamp of when the record was synced via ingestion
{% enddocs %}

{% docs dim_work_invoices_source__client_profile_id %}
On a Work Invoice, this represents the Profile of the invoice recipient
{% enddocs %}

{% docs dim_work_invoices_source__num_refunds_issued %}
Count of refunds issued for a particular invoice.
{% enddocs %}

{% docs dim_work_invoices_source__total_refunded_amount_usd %}
Total amount refunded against an invoice, converted to USD based on internal Deel FX rates
{% enddocs %}

{% docs dim_work_invoices_source__first_refund_issued_date %}
Date of the first refund issued against an invoice
{% enddocs %}

{% docs dim_work_invoices_source__last_refund_issued_date %}
Date of the most recent refund issued against an invoice
{% enddocs %}
