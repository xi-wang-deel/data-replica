 # int_child_invoices

{% docs int_child_invoices__actual_amount_paid %}
amount received in the payment currency
{% enddocs %}

{% docs int_child_invoices__automation_rule_id %}
References public.automationrules.id
{% enddocs %}

{% docs int_child_invoices__autopay_rule_id %}
References public.automationrules.id
{% enddocs %}

{% docs int_child_invoices__autopilot_root_invoice_id %}

{% enddocs %}

{% docs int_child_invoices__contract_id %}
References public.contract.id
{% enddocs %}

{% docs int_child_invoices__contractor_profile_id %}
References public.profile.id for contractor profile type
{% enddocs %}

{% docs int_child_invoices__contractor_tx_id %}
Reference to transaction table (outgoing transaction to contractor balance), public.transaction.id
{% enddocs %}

{% docs int_child_invoices__eor_team_id %}
References public.teams.id
{% enddocs %}

{% docs int_child_invoices__external_transaction_id %}
External payment system transaction id from stripe | paypal | wire transfer ref
{% enddocs %}

{% docs int_child_invoices__invoice_id %}
Primary key
{% enddocs %}

{% docs int_child_invoices__invoice_oid %}
alphanumeric id (also used as slug name for invoice)
{% enddocs %}

{% docs int_child_invoices__is_early_paid %}
is invoice was early paid to contractor
{% enddocs %}

{% docs int_child_invoices__is_paid %}
Whether or not the invoice is paid
{% enddocs %}

{% docs int_child_invoices__moved_to_processing_by_user_id %}
References public.users.id
{% enddocs %}

{% docs int_child_invoices__organization_id %}
References public.organization.id
{% enddocs %}

{% docs int_child_invoices__organization_payment_terms_id %}
referencing the organization payment terms used to calculate the statement due date, public.organization_payment_terms.id
{% enddocs %}

{% docs int_child_invoices__payment_method_id %}
References public.paymentmethods.id
{% enddocs %}

{% docs int_child_invoices__profile_id %}
References public.profile.id
{% enddocs %}

{% docs int_child_invoices__proof_of_payment_file_id %}
References public.files.id
{% enddocs %}

{% docs int_child_invoices__reactivated_invoice_id %}
id of new invoice created on reactivation
{% enddocs %}

{% docs int_child_invoices__recipient_legal_entity_id %}
Legal entity id of invoice recipient, public.legalentities.id
{% enddocs %}

{% docs int_child_invoices__root_invoice_id %}
When not null, this is the root invoice when part of a mass-payment invoice.

Typically (most of the time), the root invoice corresponds to what Engineering defines as a parent invoice (i.e. a wrapper invoice for mass payments).
However, the root invoice for child credit note invoices is a refund statement invoice. For analytics purposes, we also consider refund statements to be parent invoices.
Also note, refund statements are only issued for child credit notes when the original invoice was paid by the client (and wasn't credited while in pending status)

See the definition for is_parent_invoice for more information.
{% enddocs %}

{% docs int_child_invoices__sender_legal_entity_id %}
Legal entity id of invoice sender, public.legalentities.id
{% enddocs %}

{% docs int_child_invoices__shield_msa_invoice_id %}
Shield msa invoice id. References public.invoice.id.
{% enddocs %}

{% docs int_child_invoices__team_id %}
References public.teams.id
{% enddocs %}

{% docs int_child_invoices__transaction_id %}
Reference to transaction table (incoming transaction for client balance), public.transaction.id
{% enddocs %}

{% docs int_child_invoices__adjustment %}
extra amount adjustment
{% enddocs %}

{% docs int_child_invoices__amount %}
subTotal + totalTax: sum of the hourly and service report amounts and corresponding line level taxes
{% enddocs %}

{% docs int_child_invoices__approval_required_reason %}
Reason for approval being required
{% enddocs %}

{% docs int_child_invoices__beneficiary_details %}
Details of the beneficiary
{% enddocs %}

{% docs int_child_invoices__can_release_funds %}
boolean to specify whether the invoice funds can be released to the invoice beneficiary
{% enddocs %}

{% docs int_child_invoices__cancellation_reason %}
Reason for invoice cancellation
{% enddocs %}

{% docs int_child_invoices__charge_back %}
Timestamp of charge back
{% enddocs %}

{% docs int_child_invoices__credit_reason %}
Reason for a credit note to be created
{% enddocs %}

{% docs int_child_invoices__currency %}
currency to use for invoice (contract currency)
{% enddocs %}

{% docs int_child_invoices__currency_rates %}
currency exchange rate when this invoice was created
{% enddocs %}

{% docs int_child_invoices__deel_fee %}
fees to pay to deel (in USD)
{% enddocs %}

{% docs int_child_invoices__description %}
Extra text description to show in list
{% enddocs %}

{% docs int_child_invoices__exchange_fee %}
exchange fee determined by invoice and payment currencies
{% enddocs %}

{% docs int_child_invoices__exchange_fees %}
list of all payment exchange fees
{% enddocs %}

{% docs int_child_invoices__fee %}
fee related to Invoice->payment_method, setting on pay for invoice (one of Invoice->paymentFees value)
{% enddocs %}

{% docs int_child_invoices__fee_credit_applied %}
Invoice credit applied to the amount (lc)
{% enddocs %}

{% docs int_child_invoices__filename %}
custom filename to use
{% enddocs %}

{% docs int_child_invoices__fx_fees_params %}
Exchange fees parameters
{% enddocs %}

{% docs int_child_invoices__is_auto %}

{% enddocs %}

{% docs int_child_invoices__is_organization_payment %}
to easily filter root invoices containing only global organization invoices and are not related to any specific team
{% enddocs %}

{% docs int_child_invoices__is_paid_to_contractor %}
true when money from invoice payment paid to contractor
{% enddocs %}

{% docs int_child_invoices__is_parent_invoice %}
Whether or not the invoice is considered a parent invoice. 
A parent invoice is an invoice whose contract ID is -223 or -200 (Engineering's definition) or -218 (refund statement, we add this contract id for analytics purposes).
{% enddocs %}

{% docs int_child_invoices__is_payable_off_platform %}
Flag to indicate if invoice is paid outside the platform
{% enddocs %}

{% docs int_child_invoices__is_sealed %}
Whether or not the invoice is sealed
{% enddocs %}

{% docs int_child_invoices__is_written_off %}
Flag to indicate if an invoice has been written off
{% enddocs %}

{% docs int_child_invoices__payment_amount %}
payment amount in the payment currency
{% enddocs %}

{% docs int_child_invoices__payment_currency %}
currency to use for receipts (client paid)
{% enddocs %}

{% docs int_child_invoices__payment_fees %}
list of all related fees (deel, wire transfer etc)
{% enddocs %}

{% docs int_child_invoices__payment_method %}
method used to pay for this invoice
{% enddocs %}

{% docs int_child_invoices__payment_method_fees %}
Fees associated with payment method
{% enddocs %}

{% docs int_child_invoices__payment_method_type %}
Type of payment method.

* pull: Deel initiates payment, e.g. automatic debit, etc.
* push: client initiates payment, e.g. Deel gives client payment information and client transfers money from their bank using that information
{% enddocs %}

{% docs int_child_invoices__period_end %}
End of the period
{% enddocs %}

{% docs int_child_invoices__period_start %}
Start of the period
{% enddocs %}

{% docs int_child_invoices__preserve %}
when true this invoice won’t be invalidated
{% enddocs %}

{% docs int_child_invoices__provider_variable %}

{% enddocs %}

{% docs int_child_invoices__reconciled_amount %}
Real reconciled amount of the payment statement, sum of all the related payment transactions.
{% enddocs %}

{% docs int_child_invoices__reconciliation_status %}
Represents the reconciliation status of the payment statement
{% enddocs %}

{% docs int_child_invoices__ref %}
external invoice reference
{% enddocs %}

{% docs int_child_invoices__refund_for %}
this invoice refunds the invoice with the mentioned id
{% enddocs %}

{% docs int_child_invoices__sharing_enabled %}
boolean to specify whether the payment sharing feature is enabled
{% enddocs %}

{% docs int_child_invoices__shield_exchange_fee %}
shield exchange fee determined by payment method currency
{% enddocs %}

{% docs int_child_invoices__shield_is_prepared %}
Whether or not shield is prepared
{% enddocs %}

{% docs int_child_invoices__shield_shielded_status %}

{% enddocs %}

{% docs int_child_invoices__skip_releasing_balance %}
Whether or not to skip releasing balance
{% enddocs %}

{% docs int_child_invoices__skipped_reason %}
The reason why an invoice was skipped
{% enddocs %}

{% docs int_child_invoices__source_of_revenue %}
If revenue is from invoice total or only certain items on it
{% enddocs %}

{% docs int_child_invoices__status %}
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

{% docs int_child_invoices__sub_total %}
sum of the amounts of hourly and service reports
{% enddocs %}

{% docs int_child_invoices__terminate_contract_after_payment %}
indicates whether to terminate contarct after payment or not
{% enddocs %}

{% docs int_child_invoices__total_tax %}
sum of line level taxes associated with hourly and service reports (in line_item_taxes table)
{% enddocs %}

{% docs int_child_invoices__type %}
Invoice type
{% enddocs %}

{% docs int_child_invoices__user_rates %}
exchange rates that will cover/hide exchange fees
{% enddocs %}

{% docs int_child_invoices__cancelled_at %}
Timestamp when the invoice was cancelled
{% enddocs %}

{% docs int_child_invoices__created_at %}
Timestamp when the invoice record was created
{% enddocs %}

{% docs int_child_invoices__deleted_at %}
Timestamp when the invoice record was soft-deleted
{% enddocs %}

{% docs int_child_invoices__due_date %}
timestamp when invoice is due.

This logic is made up of (including) netx terms. 

e.g. If an organization has NET30 condition applied, 30 days will be added to the base date we calculate due_date (issued_at / due, depending)
{% enddocs %}

{% docs int_child_invoices__issued_at %}
Timestamp when the invoice was issued
{% enddocs %}

{% docs int_child_invoices__money_received_at %}
timestamp when we received actual payment
{% enddocs %}

{% docs int_child_invoices__paid_at %}
timestamp when client paid
{% enddocs %}

{% docs int_child_invoices__payment_processed_at %}
timestamp when we moved the invoice to paid but it is possible that deel has not received the money yet
{% enddocs %}

{% docs int_child_invoices__processed_at %}
date when the invoice was processed, it can happen when the invoice is paid or before Deel receives the funds if it is trusted to receive the money later on. The invoice processing step means that any business logic to release the invoice goods is triggered, it usually means allowing releasing the invoice funds when the invoice is due regardless of client payment status
{% enddocs %}

{% docs int_child_invoices__released_by_date %}
when the contractor money is released
{% enddocs %}

{% docs int_child_invoices__updated_at %}
Timestamp when the invoice record was last updated
{% enddocs %}

{% docs int_child_invoices___fivetran_deleted %}
Whether or not the record is deleted via Fivetran
{% enddocs %}

{% docs int_child_invoices___fivetran_synced %}
Timestamp of when the record was synced via Fivetran
{% enddocs %}

{% docs int_child_invoices__is_overdue %}
Boolean for child invoices being overdue. This logic comes from credit control engineers and can be found here:
https://wiki.deel.network/i/18900#inner-dashboard-query-for-overdue-invoices
{% enddocs %}

{% docs int_child_invoices__num_refunds_issued %}
Count of refunds issued for a particular invoice.
{% enddocs %}

{% docs int_child_invoices__total_refunded_amount_usd %}
Total amount refunded against an invoice, converted to USD based on internal Deel FX rates
{% enddocs %}

{% docs int_child_invoices__refund_amount_lc %}
Total amount refunded against an invoice, in local currency
{% enddocs %}

{% docs int_child_invoices__first_refund_issued_date %}
Date of the first refund issued against an invoice
{% enddocs %}

{% docs int_child_invoices__last_refund_issued_date %}
Date of the most recent refund issued against an invoice
{% enddocs %}

{% docs int_child_invoices__netx_description %}
Most recent active organization payment terms description, example Net 30, Net 15.
{% enddocs %}

{% docs int_child_invoices__netx_type %}
Most recent active organization payment terms type
{% enddocs %}

{% docs int_child_invoices__netx_days_until_payment_due %}
Number of days until invoice is due
{% enddocs %}

{% docs int_child_invoices__invoice_pdf_document_label %}
The document label id that is displayed on the invoice PDF, in the format "INV-XXXX-XXXXXX"
{% enddocs %}

{% docs int_invoice_attributes__is_paid_with_autopay %}
Flags if an invoice is paid with autopay -> true if the invoice is paid with autobilling and the payment method type is pull
{% enddocs %}

{% docs int_child_invoices__admin_invoice_cycle_type %}
Type of Invoice Cycle as shows up on Contract Details - Payment Cycles modal in admin: one_off, internal_data, cycle
{% enddocs %}