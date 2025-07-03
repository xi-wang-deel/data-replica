# dim_client_payment_statements_source

{% docs dim_client_payment_statements_source__actual_amount_paid %}
amount received in the payment currency
{% enddocs %}

{% docs dim_client_payment_statements_source__automation_rule_id %}
References public.automationrules.id
{% enddocs %}

{% docs dim_client_payment_statements_source__autopay_rule_id %}
References public.automationrules.id
{% enddocs %}

{% docs dim_client_payment_statements_source__autopilot_root_invoice_id %}

{% enddocs %}

{% docs dim_client_payment_statements_source__contract_id %}
References public.contract.id
{% enddocs %}

{% docs dim_client_payment_statements_source__contractor_profile_id %}
References public.profile.id for contractor profile type
{% enddocs %}

{% docs dim_client_payment_statements_source__contractor_tx_id %}
Reference to transaction table (outgoing transaction to contractor balance), public.transaction.id
{% enddocs %}

{% docs dim_client_payment_statements_source__eor_team_id %}
References public.teams.id
{% enddocs %}

{% docs dim_client_payment_statements_source__external_transaction_id %}
External payment system transaction id from stripe | paypal | wire transfer ref
{% enddocs %}

{% docs dim_client_payment_statements_source__invoice_id %}
Primary key
{% enddocs %}

{% docs dim_client_payment_statements_source__invoice_oid %}
Primary key and alphanumeric id
{% enddocs %}

{% docs dim_client_payment_statements_source__is_early_paid %}
is invoice was early paid to contractor
{% enddocs %}

{% docs dim_client_payment_statements_source__is_paid %}
Whether or not the invoice is paid
{% enddocs %}

{% docs dim_client_payment_statements_source__moved_to_processing_by_user_id %}
References public.users.id
{% enddocs %}

{% docs dim_client_payment_statements_source__organization_uuid %}
References public.organization.uuid
{% enddocs %}

{% docs dim_client_payment_statements_source__organization_payment_terms_id %}
referencing the organization payment terms used to calculate the statement due date, public.organization_payment_terms.id
{% enddocs %}

{% docs dim_client_payment_statements_source__payment_method_id %}
References public.paymentmethods.id
{% enddocs %}

{% docs dim_client_payment_statements_source__profile_id %}
References public.profile.id
{% enddocs %}

{% docs dim_client_payment_statements_source__proof_of_payment_file_id %}
References public.files.id
{% enddocs %}

{% docs dim_client_payment_statements_source__reactivated_invoice_id %}
id of new invoice created on reactivation
{% enddocs %}

{% docs dim_client_payment_statements_source__recipient_legal_entity_id %}
Legal entity id of invoice recipient, public.legalentities.id
{% enddocs %}

{% docs dim_client_payment_statements_source__root_invoice_id %}
When not null, this is the root invoice when part of a mass-payment invoice.

Typically (most of the time), the root invoice corresponds to what Engineering defines as a parent invoice (i.e. a wrapper invoice for mass payments).
However, the root invoice for child credit note invoices is a refund statement invoice. For analytics purposes, we also consider refund statements to be parent invoices.
Also note, refund statements are only issued for child credit notes when the original invoice was paid by the client (and wasn't credited while in pending status)

See the definition for is_parent_invoice for more information.
{% enddocs %}

{% docs dim_client_payment_statements_source__sender_legal_entity_id %}
Legal entity id of invoice sender, public.legalentities.id
{% enddocs %}

{% docs dim_client_payment_statements_source__shield_msa_invoice_id %}
Shield msa invoice id. References public.invoice.id.
{% enddocs %}

{% docs dim_client_payment_statements_source__team_id %}
References public.teams.id
{% enddocs %}

{% docs dim_client_payment_statements_source__transaction_id %}
Reference to transaction table (incoming transaction for client balance), public.transaction.id
{% enddocs %}

{% docs dim_client_payment_statements_source__adjustment %}
extra amount adjustment
{% enddocs %}

{% docs dim_client_payment_statements_source__amount %}
subTotal + totalTax: sum of the hourly and service report amounts and corresponding line level taxes
{% enddocs %}

{% docs dim_client_payment_statements_source__approval_required_reason %}
Reason for approval being required
{% enddocs %}

{% docs dim_client_payment_statements_source__beneficiary_details %}
Details of the beneficiary
{% enddocs %}

{% docs dim_client_payment_statements_source__can_release_funds %}
boolean to specify whether the invoice funds can be released to the invoice beneficiary
{% enddocs %}

{% docs dim_client_payment_statements_source__cancellation_reason %}
Reason for invoice cancellation
{% enddocs %}

{% docs dim_client_payment_statements_source__charge_back %}
Timestamp of charge back
{% enddocs %}

{% docs dim_client_payment_statements_source__credit_reason %}
Reason for a credit note to be created
{% enddocs %}

{% docs dim_client_payment_statements_source__currency %}
currency to use for invoice (contract currency)
{% enddocs %}

{% docs dim_client_payment_statements_source__currency_rates %}
currency exchange rate when this invoice was created
{% enddocs %}

{% docs dim_client_payment_statements_source__deel_fee %}
fees to pay to deel (in USD)
{% enddocs %}

{% docs dim_client_payment_statements_source__description %}
Extra text description to show in list
{% enddocs %}

{% docs dim_client_payment_statements_source__exchange_fee %}
exchange fee determined by invoice and payment currencies
{% enddocs %}

{% docs dim_client_payment_statements_source__exchange_fees %}
list of all payment exchange fees
{% enddocs %}

{% docs dim_client_payment_statements_source__fee %}
fee related to Invoice->payment_method, setting on pay for invoice (one of Invoice->paymentFees value)
{% enddocs %}

{% docs dim_client_payment_statements_source__fee_credit_applied %}
Invoice credit applied to the amount (lc)
{% enddocs %}

{% docs dim_client_payment_statements_source__filename %}
custom filename to use
{% enddocs %}

{% docs dim_client_payment_statements_source__fx_fees_params %}
Exchange fees parameters
{% enddocs %}

{% docs dim_client_payment_statements_source__is_auto %}

{% enddocs %}

{% docs dim_client_payment_statements_source__is_organization_payment %}
to easily filter root invoices containing only global organization invoices and are not related to any specific team
{% enddocs %}

{% docs dim_client_payment_statements_source__is_paid_to_contractor %}
true when money from invoice payment paid to contractor
{% enddocs %}

{% docs dim_client_payment_statements_source__is_parent_invoice %}
Whether or not the invoice is considered a parent invoice. 
A parent invoice is an invoice whose contract ID is -223 or -200 (Engineering's definition) or -218 (refund statement, we add this contract id for analytics purposes).
{% enddocs %}

{% docs dim_client_payment_statements_source__is_payable_off_platform %}
Flag to indicate if invoice is paid outside the platform
{% enddocs %}

{% docs dim_client_payment_statements_source__is_sealed %}
Whether or not the invoice is sealed
{% enddocs %}

{% docs dim_client_payment_statements_source__is_written_off %}
Flag to indicate if an invoice has been written off
{% enddocs %}

{% docs dim_client_payment_statements_source__payment_amount %}
payment amount in the payment currency
{% enddocs %}

{% docs dim_client_payment_statements_source__payment_currency %}
currency to use for receipts (client paid)
{% enddocs %}

{% docs dim_client_payment_statements_source__payment_fees %}
list of all related fees (deel, wire transfer etc)
{% enddocs %}

{% docs dim_client_payment_statements_source__payment_method %}
method used to pay for this invoice
{% enddocs %}

{% docs dim_client_payment_statements_source__payment_method_fees %}
Fees associated with payment method
{% enddocs %}

{% docs dim_client_payment_statements_source__payment_method_type %}
Type of payment method.

* pull: Deel initiates payment, e.g. automatic debit, etc.
* push: client initiates payment, e.g. Deel gives client payment information and client transfers money from their bank using that information
{% enddocs %}

{% docs dim_client_payment_statements_source__period_end %}
End of the period
{% enddocs %}

{% docs dim_client_payment_statements_source__period_start %}
Start of the period
{% enddocs %}

{% docs dim_client_payment_statements_source__preserve %}
when true this invoice won’t be invalidated
{% enddocs %}

{% docs dim_client_payment_statements_source__provider_variable %}

{% enddocs %}

{% docs dim_client_payment_statements_source__reconciled_amount %}
Real reconciled amount of the payment statement, sum of all the related payment transactions.
{% enddocs %}

{% docs dim_client_payment_statements_source__reconciliation_status %}
Represents the reconciliation status of the payment statement
{% enddocs %}

{% docs dim_client_payment_statements_source__ref %}
external invoice reference
{% enddocs %}

{% docs dim_client_payment_statements_source__refund_for %}
this invoice refunds the invoice with the mentioned id
{% enddocs %}

{% docs dim_client_payment_statements_source__sharing_enabled %}
boolean to specify whether the payment sharing feature is enabled
{% enddocs %}

{% docs dim_client_payment_statements_source__shield_exchange_fee %}
shield exchange fee determined by payment method currency
{% enddocs %}

{% docs dim_client_payment_statements_source__shield_is_prepared %}
Whether or not shield is prepared
{% enddocs %}

{% docs dim_client_payment_statements_source__shield_shielded_status %}

{% enddocs %}

{% docs dim_client_payment_statements_source__skip_releasing_balance %}
Whether or not to skip releasing balance
{% enddocs %}

{% docs dim_client_payment_statements_source__skipped_reason %}
The reason why an invoice was skipped
{% enddocs %}

{% docs dim_client_payment_statements_source__source_of_revenue %}
If revenue is from invoice total or only certain items on it
{% enddocs %}

{% docs dim_client_payment_statements_source__status %}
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

{% docs dim_client_payment_statements_source__sub_total %}
sum of the amounts of hourly and service reports
{% enddocs %}

{% docs dim_client_payment_statements_source__terminate_contract_after_payment %}
indicates whether to terminate contarct after payment or not
{% enddocs %}

{% docs dim_client_payment_statements_source__total_tax %}
sum of line level taxes associated with hourly and service reports (in line_item_taxes table)
{% enddocs %}

{% docs dim_client_payment_statements_source__type %}
Invoice type
{% enddocs %}

{% docs dim_client_payment_statements_source__user_rates %}
exchange rates that will cover/hide exchange fees
{% enddocs %}

{% docs dim_client_payment_statements_source__cancelled_at %}
Timestamp when the invoice was cancelled
{% enddocs %}

{% docs dim_client_payment_statements_source__created_at %}
Timestamp when the invoice record was created
{% enddocs %}

{% docs dim_client_payment_statements_source__deleted_at %}
Timestamp when the invoice record was soft-deleted
{% enddocs %}

{% docs dim_client_payment_statements_source__due_date %}
timestamp when invoice is due
{% enddocs %}

{% docs dim_client_payment_statements_source__issued_at %}
Timestamp when the invoice was issued
{% enddocs %}

{% docs dim_client_payment_statements_source__money_received_at %}
timestamp when we received actual payment
{% enddocs %}

{% docs dim_client_payment_statements_source__paid_at %}
timestamp when client paid
{% enddocs %}

{% docs dim_client_payment_statements_source__payment_processed_at %}
timestamp when we moved the invoice to paid but it is possible that deel has not received the money yet
{% enddocs %}

{% docs dim_client_payment_statements_source__processed_at %}
date when the invoice was processed, it can happen when the invoice is paid or before Deel receives the funds if it is trusted to receive the money later on. The invoice processing step means that any business logic to release the invoice goods is triggered, it usually means allowing releasing the invoice funds when the invoice is due regardless of client payment status
{% enddocs %}

{% docs dim_client_payment_statements_source__released_by_date %}
when the contractor money is released
{% enddocs %}

{% docs dim_client_payment_statements_source__updated_at %}
Timestamp when the invoice record was last updated
{% enddocs %}

{% docs dim_client_payment_statements_source___fivetran_deleted %}
Whether or not the record is deleted via Fivetran
{% enddocs %}

{% docs dim_client_payment_statements_source___fivetran_synced %}
Timestamp of when the record was synced via Fivetran
{% enddocs %}

{% docs dim_client_payment_statements_source__deeL_reference %}
External invoice reference that is on the customer Payment Statement from Deel
{% enddocs %}

{% docs dim_client_payment_statements__payment_received_date %}
Date that Deel received the money in a given Bank account for a client's payment
{% enddocs %}

{% docs dim_client_payment_statements__processed_date %}
Date that Deel started processing the payment for a client's statement
{% enddocs %}