# stg_deel_client_payments__payment_statements

{% docs stg_deel_client_payments__payment_statements__payment_statement_id %}
Unique key of the model
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__team_id %}
reference to the team related to the payment statement when a client is paying for a single team, when this column is null it means it is a payment for multiple teams, used mostly to keep track of per team autopay statements
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__organization_payment_terms_id %}
referencing the organization payment terms used to calculate the statement due date
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__payment_approval_automation_rule_id %}
reference to the automation rule used to approve the payment
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__organization_id %}
reference to the organization related to the payment statement
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__paid_at %}
timestamp when payment statement was moved to paid
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__actual_amount_paid %}
amount received in the payment currency after an adjustment
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__payment_provider_reference %}
<code><b>SENSITIVE</b></code> external payment system transaction id from stripe|gocardless|brex transfer ref
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__moved_to_processing_by_user_id %}
referencing the user who moved the payment to processing
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__recipient_legal_entity_id %}
reference to the recipient legal entity, usually the client legal entity
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__payment_method_id %}
payment method id used for the payment
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__autopay_rule_id %}
foreign key into AutomationRules table for autopay automations
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__public_id %}
alphanumeric id (also used as slug name for invoice)
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__sender_legal_entity_id %}
reference to the recipient legal entity, usually Deel legal entity
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__shield_msa_invoice_id %}
references the msa invoice that generated the payment statement
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__payment_type %}
type of the payment statement, when MASS_PAY type is set, it means the client initiated the payment manually through the UI, when AUTOPAY value is set, it means the payment statement was created automatically by the system
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__payment_currency %}
currency used for the payment
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__cancellation_reason %}
TBD
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__payment_method %}
TBD
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__reconciliation_status %}
Represents the reconciliation status of the payment statement
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__status %}
payment statement status:
                    pending - quote mode, waiting for client to initiate payment,
                    preprocessing - in the middle of payment process
                    processing - payment initiated,
                    paid - payment received,
                    cancelled - cancelled payment
                    failed - failed payment
                    awaiting_payment - payment statement was auto generated for new flow;
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__approval_required_reason %}
reason why manual review is required for the automation
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__deel_reference %}
deel string reference used to identify payments received when clients use manual payment methods like bank transfer
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__payment_processing_fee %}
payment processing fee, value changes depending on the payment method used
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__allocated_amount %}
TBD
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__payment_amount_due %}
the amount the client is left to pay after any applicable deduction (example client balance, fee credits, etc)
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__payment_amount %}
payment amount in the payment currency
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__fee_credit_applied %}
the fee credit used to pay for the statement in payment currency
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__amount %}
total amount of the payment statement in the payment currency using market rates
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__reconciled_amount %}
Real reconciled amount of the payment statement, sum of all the related payment transactions.
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__payment_initiated_by %}
client id (reference to profile table) who initiated the payment
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__payment_balance_amount %}
the amount that was used from the clients balance
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__deel_fee %}
total of deel percentage fees in the payment statement
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__exchange_fee %}
total exchange fee for the payment statement, is the sum of the exchange fee on each payment invoice exchange fee
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements___fivetran_deleted %}
TBD
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__after_payment_actions_processed %}
means the payment statement finished all operations needed to be moved to processing completely
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__sharing_enabled %}
boolean to specify whether the payment sharing feature is enabled
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__is_organization_payment %}
to easily filter root invoices containing only global organization invoices and are not related to any specific team
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements___fivetran_synced %}
TBD
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__charge_back %}
date of when a chargeback on the payment statement happened
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__due_date %}
timestamp when invoice is due
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__updated_at %}
TBD
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__cancelled_at %}
timestamp when client cancelled invoice
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__money_received_at %}
timestamp when Deel received actual payment
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__processing_at %}
timestamp when payment statement was moved to processing
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__created_at %}
TBD
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__payment_approved_at %}
date when the payment was approved to allow release of funds, it can happen when the invoice is paid or before Deel receives the funds if it is trusted to receive the money later on. The invoice processing step means that any business logic to release the invoice goods is triggered, it usually means allowing releasing the invoice funds when the invoice is due regardless of client payment status
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__payment_fees %}
list of all related fees (deel, wire transfer etc)
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__exchange_fees %}
list of all payment exchange fees in payment currency
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__beneficiary_details %}
beneficiary payment details like bank account, name, etc, usually referred to a deel account
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__rates %}
currency exchange rate when model invoice was created
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__fx_fees_params %}
list of all deel internal exchange fees rates at the moment of invoice creation
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__user_rates %}
currency exchange rate that cover exchange/fees
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__payment_method_fees %}
object structure to denote each payment processing fee per currency and payment currency
{% enddocs %}

{% docs stg_deel_client_payments__payment_statements__fx_exchange_fee_payment_currency %}
Exchange rate for the payment currency
{% enddocs%}

{% docs stg_deel_client_payments__payment_statements__ps_payment_currency_rate %}
Rate for the payment currency, as included in the rates column
{% enddocs%}

{% docs stg_deel_client_payments__payment_statements__ps_fx_risks %}
Risks in the payment statement, as included in the risks column
{% enddocs%}

{% docs stg_deel_client_payments__payment_statements__ps_fx_risk %}
Risk in the payment statement, as included in the risks column
{% enddocs%}
