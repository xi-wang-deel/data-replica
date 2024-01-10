# stg_stripe_deel__charges

{% docs stg_stripe_deel__charges__stripe_charge_id %}
Primary key
{% enddocs %}

{% docs stg_stripe_deel__charges__stripe_balance_transaction_id %}
Link to stripe balance transactions table
{% enddocs %}

{% docs stg_stripe_deel__charges__stripe_bank_account_id %}
Link to stripe bank account table
{% enddocs %}

{% docs stg_stripe_deel__charges__stripe_card_id %}
Link to stripe card table
{% enddocs %}

{% docs stg_stripe_deel__charges__stripe_customer_id %}
Link to stripe customer table
{% enddocs %}

{% docs stg_stripe_deel__charges__stripe_invoice_id %}
Link to stripe invoice table
{% enddocs %}

{% docs stg_stripe_deel__charges__stripe_payment_intent_id %}
Link to stripe payment intent table
{% enddocs %}

{% docs stg_stripe_deel__charges__stripe_payment_method_id %}
Link to stripe payment method table
{% enddocs %}

{% docs stg_stripe_deel__charges__stripe_source_id %}
Link to stripe source table
{% enddocs %}

{% docs stg_stripe_deel__charges__stripe_transfer_id %}
Link to stripe transfer table
{% enddocs %}

{% docs stg_stripe_deel__charges__connected_account_id %}
Link to stripe account table
{% enddocs %}

{% docs stg_stripe_deel__charges__invoice_id %}
external invoice id ref
{% enddocs %}

{% docs stg_stripe_deel__charges__application %}
application, null
{% enddocs %}

{% docs stg_stripe_deel__charges__billing_detail_address_city %}
Address billing details city
{% enddocs %}

{% docs stg_stripe_deel__charges__billing_detail_address_country %}
Address billing details country
{% enddocs %}

{% docs stg_stripe_deel__charges__billing_detail_address_line_1 %}
Address billing details line 1
{% enddocs %}

{% docs stg_stripe_deel__charges__billing_detail_address_line_2 %}
Address billing details line 2
{% enddocs %}

{% docs stg_stripe_deel__charges__billing_detail_address_postal_code %}
Address billing details postcode
{% enddocs %}

{% docs stg_stripe_deel__charges__billing_detail_address_state %}
Address billing details state
{% enddocs %}

{% docs stg_stripe_deel__charges__billing_detail_email %}
User email
{% enddocs %}

{% docs stg_stripe_deel__charges__billing_detail_name %}
User full name
{% enddocs %}

{% docs stg_stripe_deel__charges__billing_detail_phone %}
User phone number
{% enddocs %}

{% docs stg_stripe_deel__charges__calculated_statement_descriptor %}
Some Deel ref
{% enddocs %}

{% docs stg_stripe_deel__charges__currency %}
Transaction currency
{% enddocs %}

{% docs stg_stripe_deel__charges__description %}
Transaction description
{% enddocs %}

{% docs stg_stripe_deel__charges__destination %}
destination, null
{% enddocs %}

{% docs stg_stripe_deel__charges__failure_code %}
Reason for transaction failure
{% enddocs %}

{% docs stg_stripe_deel__charges__failure_message %}
Description for transaction failure
{% enddocs %}

{% docs stg_stripe_deel__charges__fraud_details_user_report %}
If transaction is considered 'fraudulent'
{% enddocs %}

{% docs stg_stripe_deel__charges__fraud_details_stripe_report %}
If transaction is considered 'fraudulent'
{% enddocs %}

{% docs stg_stripe_deel__charges__on_behalf_of %}
on behalf of, null
{% enddocs %}

{% docs stg_stripe_deel__charges__outcome_network_status %}
'declined_by_network', 'approved_by_network', 'not_sent_to_network', or 'reversed_after_approval'
{% enddocs %}

{% docs stg_stripe_deel__charges__outcome_reason %}
Reason for outcome
{% enddocs %}

{% docs stg_stripe_deel__charges__outcome_risk_level %}
'unknown', 'not_assessed', 'normal, 'elevated', or 'highest'
{% enddocs %}

{% docs stg_stripe_deel__charges__outcome_seller_message %}
Reason for decline
{% enddocs %}

{% docs stg_stripe_deel__charges__outcome_type %}
'invalid', 'issuer_declined', 'blocked', or 'authorized'
{% enddocs %}

{% docs stg_stripe_deel__charges__receipt_email %}
Email for receipt
{% enddocs %}

{% docs stg_stripe_deel__charges__receipt_number %}
Number of receipt
{% enddocs %}

{% docs stg_stripe_deel__charges__receipt_url %}
URL to access receipt
{% enddocs %}

{% docs stg_stripe_deel__charges__shipping_address_city %}
Address shipping details city
{% enddocs %}

{% docs stg_stripe_deel__charges__shipping_address_country %}
Address shipping details country
{% enddocs %}

{% docs stg_stripe_deel__charges__shipping_address_line_1 %}
Address shipping details line 1
{% enddocs %}

{% docs stg_stripe_deel__charges__shipping_address_line_2 %}
Address shipping details line 2
{% enddocs %}

{% docs stg_stripe_deel__charges__shipping_address_postal_code %}
Address shipping details postcode
{% enddocs %}

{% docs stg_stripe_deel__charges__shipping_address_state %}
Address shipping details state
{% enddocs %}

{% docs stg_stripe_deel__charges__shipping_carrier %}
shipping carrier, null
{% enddocs %}

{% docs stg_stripe_deel__charges__shipping_name %}
shipping name, null
{% enddocs %}

{% docs stg_stripe_deel__charges__shipping_phone %}
shipping phone, null
{% enddocs %}

{% docs stg_stripe_deel__charges__shipping_tracking_number %}
shipping tracking number, null
{% enddocs %}

{% docs stg_stripe_deel__charges__source_transfer %}
source transfer, null
{% enddocs %}

{% docs stg_stripe_deel__charges__statement_descriptor %}
'Deel Inc.'
{% enddocs %}

{% docs stg_stripe_deel__charges__status %}
'failed', 'succeeded', or 'pending'
{% enddocs %}

{% docs stg_stripe_deel__charges__transfer_data_destination %}
transfer data destination, null
{% enddocs %}

{% docs stg_stripe_deel__charges__transfer_group %}
transfer group, null
{% enddocs %}

{% docs stg_stripe_deel__charges__amount %}
Amount of transaction
{% enddocs %}

{% docs stg_stripe_deel__charges__amount_refunded %}
Amount of transaction refunded if there was a refund
{% enddocs %}

{% docs stg_stripe_deel__charges__application_fee_amount %}
application fee amount, null
{% enddocs %}

{% docs stg_stripe_deel__charges__outcome_risk_score %}
outcome risk score, null
{% enddocs %}

{% docs stg_stripe_deel__charges__is_captured %}
True/False, is transaction captured
{% enddocs %}

{% docs stg_stripe_deel__charges__is_livemode %}
True/False, is transaction performed live (production)
{% enddocs %}

{% docs stg_stripe_deel__charges__is_paid %}
True/False
{% enddocs %}

{% docs stg_stripe_deel__charges__is_refunded %}
True/False
{% enddocs %}

{% docs stg_stripe_deel__charges__created_at %}
Timestamp when the charge was created
{% enddocs %}


# stg_stripe_deel__disputes

{% docs stg_stripe_deel__disputes__stripe_dispute_id %}
Primary key
{% enddocs %}

{% docs stg_stripe_deel__disputes__stripe_charge_id %}
Link to stripe charges table
{% enddocs %}

{% docs stg_stripe_deel__disputes__connected_account_id %}
Link to stripe accounts table
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_duplicate_charge_id %}
Dispute evidence link to stripe charge table if duplicate charge
{% enddocs %}

{% docs stg_stripe_deel__disputes__balance_transaction %}
Link to stripe balance transaction table
{% enddocs %}

{% docs stg_stripe_deel__disputes__currency %}
Currency of transaction
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_access_activity_log %}
json of evidence dispute info
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_billing_address %}
Id of evidence billing address
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_cancellation_policy %}
null
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_cancellation_policy_disclosure %}
null
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_cancellation_rebuttal %}
null
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_customer_communication %}
Customer comms regarding dispute
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_customer_email_address %}
Dispute evidence customer email
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_customer_name %}
Dispute evidence customer name
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_customer_purchase_ip %}
Dispute evidence customer IP address
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_customer_signature %}
Dispute evidence customer signature
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_duplicate_charge_documentation %}
Dispute evidence documentation if duplicate charge
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_duplicate_charge_explanation %}
Dispute evidence explanation if duplicate charge
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_product_description %}
Dispute evidence for correct charge
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_receipt %}
Dispute evidence receipt
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_refund_policy %}
Dispute evidence providers standard refund policy
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_refund_policy_disclosure %}
Dispute evidence providers disclosure of standard refund policy
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_refund_refusal_explanation %}
Dispute evidence reason for refusal of refund
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_service_date %}
Date of dispute evidence sent
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_service_documentation %}
Dispute evidence sent documentation
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_shipping_address %}
Dispute evidence shipping address
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_shipping_carrier %}
Dispute evidence shipping carrier
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_shipping_date %}
Dispute evidence shipping date
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_shipping_documentation %}
Dispute evidence shipping documentation
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_shipping_tracking_number %}
Dispute evidence tracking number
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_uncategorized_file %}
Dispute evidence files
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_uncategorized_text %}
Dispute evidence reasons
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_details_due_by %}
Dispute evidence upload due date
{% enddocs %}

{% docs stg_stripe_deel__disputes__reason %}
Reason for dispute
{% enddocs %}

{% docs stg_stripe_deel__disputes__status %}
'lost', or 'warning_closed
{% enddocs %}

{% docs stg_stripe_deel__disputes__amount %}
Amount of transaction
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_details_submission_count %}
evidence_details_submission_count
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_details_has_evidence %}
True/False
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_details_past_due %}
True/False
{% enddocs %}

{% docs stg_stripe_deel__disputes__is_charge_refundable %}
True/False
{% enddocs %}

{% docs stg_stripe_deel__disputes__is_livemode %}
True/False, is transaction performed live (production)
{% enddocs %}

{% docs stg_stripe_deel__disputes__created_at %}
Timestamp when the dispute was created
{% enddocs %}


# stg_stripe_deel__payment_methods

{% docs stg_stripe_deel__payment_methods__stripe_payment_method_id %}
Primary key
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__stripe_customer_id %}
Link to stripe customers table
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__billing_detail_address_city %}
Address billing details city
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__billing_detail_address_country %}
Address billing details country
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__billing_detail_address_line_1 %}
Address billing details line 1
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__billing_detail_address_line_2 %}
Address billing details line 2
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__billing_detail_address_postal_code %}
Address billing details postcode
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__billing_detail_address_state %}
Address billing details state
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__billing_detail_email %}
User email
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__billing_detail_name %}
User full name
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__billing_detail_phone %}
User phone number
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__type %}
'sepa_debit', 'bacs_debit', or 'card'
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__is_livemode %}
True/False, is transaction performed live (production)
{% enddocs %}

{% docs stg_stripe_deel__payment_methods__created_at %}
Timestamp of creation for payment method
{% enddocs %}
