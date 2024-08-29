# test_dim_invoice_payment_statements

{% docs test_dim_invoice_payment_statements__actual_amount_paid %}
amount received in the payment currency
{% enddocs %}

{% docs test_dim_invoice_payment_statements__automation_rule_id %}
References public.automationrules.id
{% enddocs %}

{% docs test_dim_invoice_payment_statements__autopay_rule_id %}
References public.automationrules.id
{% enddocs %}

{% docs test_dim_invoice_payment_statements__autopilot_root_invoice_id %}

{% enddocs %}

{% docs test_dim_invoice_payment_statements__contract_id %}
References public.contract.id
{% enddocs %}

{% docs test_dim_invoice_payment_statements__contractor_profile_id %}
References public.profile.id for contractor profile type
{% enddocs %}

{% docs test_dim_invoice_payment_statements__contractor_tx_id %}
Reference to transaction table (outgoing transaction to contractor balance), public.transaction.id
{% enddocs %}

{% docs test_dim_invoice_payment_statements__eor_team_id %}
References public.teams.id
{% enddocs %}

{% docs test_dim_invoice_payment_statements__external_transaction_id %}
External payment system transaction id from stripe | paypal | wire transfer ref
{% enddocs %}

{% docs test_dim_invoice_payment_statements__invoice_id %}
Primary key
{% enddocs %}

{% docs test_dim_invoice_payment_statements__invoice_oid %}
alphanumeric id (also used as slug name for invoice)
{% enddocs %}

{% docs test_dim_invoice_payment_statements__is_early_paid %}
is invoice was early paid to contractor
{% enddocs %}

{% docs test_dim_invoice_payment_statements__is_paid %}
Whether or not the invoice is paid
{% enddocs %}

{% docs test_dim_invoice_payment_statements__moved_to_processing_by_user_id %}
References public.users.id
{% enddocs %}

{% docs test_dim_invoice_payment_statements__organization_id %}
References public.organization.id
{% enddocs %}

{% docs test_dim_invoice_payment_statements__organization_payment_terms_id %}
referencing the organization payment terms used to calculate the statement due date, public.organization_payment_terms.id
{% enddocs %}

{% docs test_dim_invoice_payment_statements__payment_method_id %}
References public.paymentmethods.id
{% enddocs %}

{% docs test_dim_invoice_payment_statements__profile_id %}
References public.profile.id
{% enddocs %}

{% docs test_dim_invoice_payment_statements__proof_of_payment_file_id %}
References public.files.id
{% enddocs %}

{% docs test_dim_invoice_payment_statements__reactivated_invoice_id %}
id of new invoice created on reactivation
{% enddocs %}

{% docs test_dim_invoice_payment_statements__recipient_legal_entity_id %}
Legal entity id of invoice recipient, public.legalentities.id
{% enddocs %}

{% docs test_dim_invoice_payment_statements__root_invoice_id %}
When not null, this is the root invoice when part of a mass-payment invoice.

Typically (most of the time), the root invoice corresponds to what Engineering defines as a parent invoice (i.e. a wrapper invoice for mass payments).
However, the root invoice for child credit note invoices is a refund statement invoice. For analytics purposes, we also consider refund statements to be parent invoices.
Also note, refund statements are only issued for child credit notes when the original invoice was paid by the client (and wasn't credited while in pending status)

See the definition for is_parent_invoice for more information.
{% enddocs %}

{% docs test_dim_invoice_payment_statements__sender_legal_entity_id %}
Legal entity id of invoice sender, public.legalentities.id
{% enddocs %}

{% docs test_dim_invoice_payment_statements__shield_msa_invoice_id %}
Shield msa invoice id. References public.invoice.id.
{% enddocs %}

{% docs test_dim_invoice_payment_statements__team_id %}
References public.teams.id
{% enddocs %}

{% docs test_dim_invoice_payment_statements__transaction_id %}
Reference to transaction table (incoming transaction for client balance), public.transaction.id
{% enddocs %}

{% docs test_dim_invoice_payment_statements__adjustment %}
extra amount adjustment
{% enddocs %}

{% docs test_dim_invoice_payment_statements__admin_dash_link %}

{% enddocs %}

{% docs test_dim_invoice_payment_statements__amount %}
subTotal + totalTax: sum of the hourly and service report amounts and corresponding line level taxes
{% enddocs %}

{% docs test_dim_invoice_payment_statements__amount_usd %}
Invoice amount in USD
{% enddocs %}

{% docs test_dim_invoice_payment_statements__approval_required_reason %}
Reason for approval being required
{% enddocs %}

{% docs test_dim_invoice_payment_statements__beneficiary_details %}
Details of the beneficiary
{% enddocs %}

{% docs test_dim_invoice_payment_statements__can_release_funds %}
boolean to specify whether the invoice funds can be released to the invoice beneficiary
{% enddocs %}

{% docs test_dim_invoice_payment_statements__cancellation_reason %}
Reason for invoice cancellation
{% enddocs %}

{% docs test_dim_invoice_payment_statements__charge_back %}
Timestamp of charge back
{% enddocs %}

{% docs test_dim_invoice_payment_statements__contract_type %}
Type of contract (payg tasks, time based, etc.)
{% enddocs %}

{% docs test_dim_invoice_payment_statements__contract_type_group %}
Shows the type of contract. There are 4 main contract type groupings deel has;
1. IC
    a. Pay as you go: pay_as_you_go_time_based, payg_tasks
    b. Fixed-term contract: ongoing_time_based
    c. Milestone: payg_milestones
2. EOR: eor
3. Direct Employee
    a. GP: global_payroll
    b. HRIS: hris_direct_employee
    C. CMOD: contractor_outside_deel
4. PEO: peo 
5. CMOD: Contractors managed outside of Deel
{% enddocs %}

{% docs test_dim_invoice_payment_statements__contract_type_main %}
Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO
6. CMOD
{% enddocs %}

{% docs test_dim_invoice_payment_statements__conversion_rate %}
conversion rate of invoice amount from original currency to target currency
{% enddocs %}

{% docs test_dim_invoice_payment_statements__credit_reason %}
Reason for a credit note to be created
{% enddocs %}

{% docs test_dim_invoice_payment_statements__currency %}
currency to use for invoice (contract currency)
{% enddocs %}

{% docs test_dim_invoice_payment_statements__currency_rates %}
currency exchange rate when this invoice was created
{% enddocs %}

{% docs test_dim_invoice_payment_statements__deel_fee %}
fees to pay to deel (in USD)
{% enddocs %}

{% docs test_dim_invoice_payment_statements__description %}
Extra text description to show in list
{% enddocs %}

{% docs test_dim_invoice_payment_statements__exchange_fee %}
exchange fee determined by invoice and payment currencies
{% enddocs %}

{% docs test_dim_invoice_payment_statements__exchange_fees %}
list of all payment exchange fees
{% enddocs %}

{% docs test_dim_invoice_payment_statements__fee %}
fee related to Invoice->payment_method, setting on pay for invoice (one of Invoice->paymentFees value)
{% enddocs %}

{% docs test_dim_invoice_payment_statements__fee_credit_applied %}
Invoice credit applied to the amount (lc)
{% enddocs %}

{% docs test_dim_invoice_payment_statements__filename %}
custom filename to use
{% enddocs %}

{% docs test_dim_invoice_payment_statements__fx_exchange_fee_local_currency %}
exchange fee associated with the invoice in payment currency
{% enddocs %}

{% docs test_dim_invoice_payment_statements__fx_exchange_fee_usd %}
FX exchange fee associated with the invoice in USD
{% enddocs %}

{% docs test_dim_invoice_payment_statements__fx_fees_params %}
Exchange fees parameters
{% enddocs %}

{% docs test_dim_invoice_payment_statements__is_auto %}

{% enddocs %}

{% docs test_dim_invoice_payment_statements__is_organization_payment %}
to easily filter root invoices containing only global organization invoices and are not related to any specific team
{% enddocs %}

{% docs test_dim_invoice_payment_statements__is_paid_to_contractor %}
true when money from invoice payment paid to contractor
{% enddocs %}

{% docs test_dim_invoice_payment_statements__is_parent_invoice %}
Whether or not the invoice is considered a parent invoice. 
A parent invoice is an invoice whose contract ID is -223 or -200 (Engineering's definition) or -218 (refund statement, we add this contract id for analytics purposes).
{% enddocs %}

{% docs test_dim_invoice_payment_statements__is_payable_off_platform %}
Flag to indicate if invoice is paid outside the platform
{% enddocs %}

{% docs test_dim_invoice_payment_statements__is_sealed %}
Whether or not the invoice is sealed
{% enddocs %}

{% docs test_dim_invoice_payment_statements__is_written_off %}
Flag to indicate if an invoice has been written off
{% enddocs %}

{% docs test_dim_invoice_payment_statements__payment_amount %}
payment amount in the payment currency
{% enddocs %}

{% docs test_dim_invoice_payment_statements__payment_amount_usd %}
Invoice payment amount in USD
{% enddocs %}

{% docs test_dim_invoice_payment_statements__payment_conversion_rate %}
conversion rate of payment amount from original currency to target currency
{% enddocs %}

{% docs test_dim_invoice_payment_statements__payment_currency %}
currency to use for receipts (client paid)
{% enddocs %}

{% docs test_dim_invoice_payment_statements__payment_fees %}
list of all related fees (deel, wire transfer etc)
{% enddocs %}

{% docs test_dim_invoice_payment_statements__payment_method %}
method used to pay for this invoice
{% enddocs %}

{% docs test_dim_invoice_payment_statements__payment_method_fees %}
Fees associated with payment method
{% enddocs %}

{% docs test_dim_invoice_payment_statements__payment_method_type %}
Type of payment method.

* pull: Deel initiates payment, e.g. automatic debit, etc.
* push: client initiates payment, e.g. Deel gives client payment information and client transfers money from their bank using that information
{% enddocs %}

{% docs test_dim_invoice_payment_statements__period_end %}
End of the period
{% enddocs %}

{% docs test_dim_invoice_payment_statements__period_start %}
Start of the period
{% enddocs %}

{% docs test_dim_invoice_payment_statements__preserve %}
when true this invoice won’t be invalidated
{% enddocs %}

{% docs test_dim_invoice_payment_statements__provider_variable %}

{% enddocs %}

{% docs test_dim_invoice_payment_statements__reconciled_amount %}
Real reconciled amount of the payment statement, sum of all the related payment transactions.
{% enddocs %}

{% docs test_dim_invoice_payment_statements__reconciliation_status %}
Represents the reconciliation status of the payment statement
{% enddocs %}

{% docs test_dim_invoice_payment_statements__ref %}
external invoice reference
{% enddocs %}

{% docs test_dim_invoice_payment_statements__refund_for %}
this invoice refunds the invoice with the mentioned id
{% enddocs %}

{% docs test_dim_invoice_payment_statements__sharing_enabled %}
boolean to specify whether the payment sharing feature is enabled
{% enddocs %}

{% docs test_dim_invoice_payment_statements__shield_exchange_fee %}
shield exchange fee determined by payment method currency
{% enddocs %}

{% docs test_dim_invoice_payment_statements__shield_is_prepared %}
Whether or not shield is prepared
{% enddocs %}

{% docs test_dim_invoice_payment_statements__shield_shielded_status %}

{% enddocs %}

{% docs test_dim_invoice_payment_statements__skip_releasing_balance %}
Whether or not to skip releasing balance
{% enddocs %}

{% docs test_dim_invoice_payment_statements__skipped_reason %}
The reason why an invoice was skipped
{% enddocs %}

{% docs test_dim_invoice_payment_statements__source_of_revenue %}
If revenue is from invoice total or only certain items on it
{% enddocs %}

{% docs test_dim_invoice_payment_statements__status %}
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

{% docs test_dim_invoice_payment_statements__sub_total %}
sum of the amounts of hourly and service reports
{% enddocs %}

{% docs test_dim_invoice_payment_statements__terminate_contract_after_payment %}
indicates whether to terminate contarct after payment or not
{% enddocs %}

{% docs test_dim_invoice_payment_statements__total_tax %}
sum of line level taxes associated with hourly and service reports (in line_item_taxes table)
{% enddocs %}

{% docs test_dim_invoice_payment_statements__type %}
Invoice type
{% enddocs %}

{% docs test_dim_invoice_payment_statements__user_rates %}
exchange rates that will cover/hide exchange fees
{% enddocs %}

{% docs test_dim_invoice_payment_statements__cancelled_at %}
Timestamp when the invoice was cancelled
{% enddocs %}

{% docs test_dim_invoice_payment_statements__created_at %}
Timestamp when the invoice record was created
{% enddocs %}

{% docs test_dim_invoice_payment_statements__deleted_at %}
Timestamp when the invoice record was soft-deleted
{% enddocs %}

{% docs test_dim_invoice_payment_statements__due_date %}
timestamp when invoice is due
{% enddocs %}

{% docs test_dim_invoice_payment_statements__issued_at %}
Timestamp when the invoice was issued
{% enddocs %}

{% docs test_dim_invoice_payment_statements__money_received_at %}
timestamp when we received actual payment
{% enddocs %}

{% docs test_dim_invoice_payment_statements__paid_at %}
timestamp when client paid
{% enddocs %}

{% docs test_dim_invoice_payment_statements__payment_processed_at %}
timestamp when we moved the invoice to paid but it is possible that deel has not received the money yet
{% enddocs %}

{% docs test_dim_invoice_payment_statements__processed_at %}
date when the invoice was processed, it can happen when the invoice is paid or before Deel receives the funds if it is trusted to receive the money later on. The invoice processing step means that any business logic to release the invoice goods is triggered, it usually means allowing releasing the invoice funds when the invoice is due regardless of client payment status
{% enddocs %}

{% docs test_dim_invoice_payment_statements__released_by_date %}
when the contractor money is released
{% enddocs %}

{% docs test_dim_invoice_payment_statements__updated_at %}
Timestamp when the invoice record was last updated
{% enddocs %}

{% docs test_dim_invoice_payment_statements___fivetran_deleted %}
Whether or not the record is deleted via Fivetran
{% enddocs %}

{% docs test_dim_invoice_payment_statements___fivetran_synced %}
Timestamp of when the record was synced via Fivetran
{% enddocs %}
