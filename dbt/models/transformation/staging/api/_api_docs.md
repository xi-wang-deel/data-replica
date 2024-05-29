# stg_api__forex  

{% docs api_forex__effective_at %}
Timestamp at which the conversion rate is effective
{% enddocs %}

{% docs api_forex__from_currency %}
ISO 4217 code of the origin currency for exchange calculation. It's only USD for now.
{% enddocs %}

{% docs api_forex__to_currency %}
ISO 4217 code of the output currency for exchange calculation
{% enddocs %}

{% docs api_forex__rate %}
Currency exchange rate for the recorded timestamp
{% enddocs %}

{% docs api_forex__inserted_at %}
Timestamp when the data was ingested
{% enddocs %}




# stg_api__raw_datadog_logs

{% docs stg_api__raw_datadog_logs__request_id %}
ID of the Deel API request.  
An API request is a message sent by a client to Deel's API to request data or perform actions, allowing clients to integrate their internal tools with Deel. This enables customizable integrations for managing payroll and compliance operations more efficiently. For more info [here](https://developer.deel.com/docs/welcome).
{% enddocs %}

{% docs stg_api__raw_datadog_logs__user_id %}
ID of the user who sent the request.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__organization_id %}
ID of the organization who sent the request.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__profile_id %}
ID of the profile who sent the request.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__oauth_client_id %}
ID of the OAuth client app.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__contract_oid %}
Oid of the contract the user created using API
{% enddocs %}

{% docs stg_api__raw_datadog_logs__base_url %}
Base url of the request.  
The base URL is the starting point for all API requests, providing the root domain where API endpoints are located.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__raw_endpoint %}
Raw endpoint of the request.  
An API endpoint is a specific URL where an API can receive requests and return responses.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__method %}
Method of the request.  
The method specifies the type of action to be performed on the API endpoint, such as get, post, put, or delete. For more info [here](https://developer.deel.com/docs/requests-1).
{% enddocs %}

{% docs stg_api__raw_datadog_logs__resource %}
Resource associated with the request.  
The resource refers to the specific data or functionality accessed through an API endpoint, like contracts, tasks, timesheets, or off-cycle payments.
The resource mapping is mainly done by grouping the `raw_endpoint ` based on the prefix names. For API reference check [here](https://developer.deel.com/reference/).
{% enddocs %}

{% docs stg_api__raw_datadog_logs__status_code %}
Status code of the request, such as 200 for successful requests, 400 for client errors, and 500 for server errors. For more info [here](https://developer.deel.com/docs/http-statuses-1#http-status-code-summary).
{% enddocs %}

{% docs stg_api__raw_datadog_logs__is_success %}
Whether the request was successful, true when `status_code` is 201 or 200.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__requested_at %}
Timestamp when the API request occured.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__response_at %}
Timestamp when the API request responded.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__resource_amount %}
The amount of a resource in response to a successful request.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__record_synced_on %}
Timestamp when the record was synced.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__resource_id %}
ID of a specific resource returned in the API response.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__resource_quantity %}
Quantity of a specific resource requested e.g. timesheets quantity.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__request %}
API request in variant. An API request is a message sent by a client to initiate an action or retrieve data.
{% enddocs %}

{% docs stg_api__raw_datadog_logs__response %}
API response in variant. An API response is the reply from the server to the client, providing the requested data or confirming the completion of the action.
{% enddocs %}


# stg_api__speedcurve

{% docs stg_api_speedcurve__site_name %}
The site where activity happened, eg "Deel"
{% enddocs %}

{% docs stg_api_speedcurve__speed_index %}
Number of milliseconds it took for content to load
{% enddocs %}

{% docs stg_api_speedcurve__first_contentful_paint %}
Number of milliseconds it took before first text or image becomes visible to users
{% enddocs %}

{% docs stg_api_speedcurve__largest_contentful_paint %}
Number of milliseconds it took before the largest element was visible to users
{% enddocs %}

{% docs stg_api_speedcurve__time_to_interactive %}
Number of milliseconds before the user was able to fully interact with the page
{% enddocs %}

{% docs stg_api_speedcurve__total_blocking_time %}
Number of milliseconds a page was blocked from reacting to user input, like a mouse click
{% enddocs %}

{% docs stg_api_speedcurve__cumulative_layout_shift %}
Measures the layout shifts that occur as users access a page
{% enddocs %}

{% docs stg_api_speedcurve__created_at %}
Time when the session was created
{% enddocs %}

# stg_api__notional_interest_rates

{% docs stg_api__notional_interest_rates__credit_base_rate %}
daily interest rate for credit balances
{% enddocs %}

{% docs stg_api__notional_interest_rates__currency %}
Currency symbol
{% enddocs %}

{% docs stg_api__notional_interest_rates__date %}
date of which interest rate is applicable
{% enddocs %}

{% docs stg_api__notional_interest_rates__debit_base_rate %}
daily interest rate for debit balances
{% enddocs %}

{% docs stg_api__notional_interest_rates__updated_at %}
updated at field
{% enddocs %}


# stg_api__stripe_disputes

{% docs stg_api__stripe_disputes__stripe_dispute_id %}
Primary key
{% enddocs %}

{% docs stg_api__stripe_disputes__balance_transaction_id %}
Foreign key to balance transactions
{% enddocs %}

{% docs stg_api__stripe_disputes__stripe_charge_id %}
Foreign key to stripe charge
{% enddocs %}

{% docs stg_api__stripe_disputes__payment_intent_id %}
Foreign key to payment intent
{% enddocs %}

{% docs stg_api__stripe_disputes__status %}
Status of dispute
{% enddocs %}

{% docs stg_api__stripe_disputes__reason %}
Reason given by cardholder for dispute
{% enddocs %}

{% docs stg_api__stripe_disputes__object %}
String representing the object’s type
{% enddocs %}

{% docs stg_api__stripe_disputes__currency %}
Three-letter ISO currency code, in lowercase
{% enddocs %}

{% docs stg_api__stripe_disputes__amount %}
Disputed amount. Usually the amount of the charge, but it can differ (usually because of currency fluctuation or because only part of the order is disputed).
{% enddocs %}

{% docs stg_api__stripe_disputes__livemode %}
Has the value true if the object exists in live mode (production) or the value false if the object exists in test mode
{% enddocs %}

{% docs stg_api__stripe_disputes__is_charge_refundable %}
If true, it’s still possible to refund the disputed payment. After the payment has been fully refunded, no further funds are withdrawn from your Stripe account as a result of this dispute.
{% enddocs %}

{% docs stg_api__stripe_disputes__created %}
Timestamp at which the object was created
{% enddocs %}

{% docs stg_api__stripe_disputes__balance_transactions %}
List of zero, one, or two balance transactions that show funds withdrawn and reinstated to your Stripe account as a result of this dispute.
{% enddocs %}

{% docs stg_api__stripe_disputes__metadata %}
Set of key-value pairs that you can attach to an object. This can be useful for storing additional information about the object in a structured format.
{% enddocs %}

{% docs stg_api__stripe_disputes__evidence_details %}
Information about the evidence submission.
{% enddocs %}

{% docs stg_api__stripe_disputes__evidence %}
Evidence provided to respond to a dispute
{% enddocs %}


# stg_api__stripe_charges

{% docs stg_api__stripe_charges__stripe_charge_id %}
Primary key
{% enddocs %}

{% docs stg_api__stripe_charges__stripe_balance_transaction_id %}
Foreign key to stripe balance transaction data
{% enddocs %}

{% docs stg_api__stripe_charges__stripe_customer_id %}
Foreign key to stripe customer data
{% enddocs %}

{% docs stg_api__stripe_charges__stripe_dispute_id %}
Foreign key to stripe dispute data
{% enddocs %}

{% docs stg_api__stripe_charges__stripe_failure_balance_transaction_id %}
Foreign key to stripe balance transaction id
ID of the balance transaction that describes the reversal of the balance on your account due to payment failure.
{% enddocs %}

{% docs stg_api__stripe_charges__stripe_invoice_id %}
Foreign key to stripe invoice data
{% enddocs %}

{% docs stg_api__stripe_charges__stripe_payment_intent_id %}
Foreign key to stripe payment intent data
{% enddocs %}

{% docs stg_api__stripe_charges__stripe_payment_method_id %}
Foreign key to stripe payment method data
{% enddocs %}

{% docs stg_api__stripe_charges__stripe_review_id %}
Foreign key to stripe review data
{% enddocs %}

{% docs stg_api__stripe_charges__stripe_source_transfer_id %}
Foreign key to to stripe source transfer data
{% enddocs %}

{% docs stg_api__stripe_charges__stripe_transfer_id %}
Foreign key to stripe transfer data
{% enddocs %}

{% docs stg_api__stripe_charges__object %}
String representing the object’s type
{% enddocs %}

{% docs stg_api__stripe_charges__application %}
ID of the Connect application that created the charge.
{% enddocs %}

{% docs stg_api__stripe_charges__application_fee %}
The application fee (if any) for the charge
{% enddocs %}

{% docs stg_api__stripe_charges__calculated_statement_descriptor %}
The full statement descriptor that is passed to card networks, and that is displayed on your customers’ credit card and bank statements. 
Allows you to see what the statement descriptor looks like after the static and dynamic portions are combined.
{% enddocs %}

{% docs stg_api__stripe_charges__currency %}
Three-letter ISO currency code, in lowercase
{% enddocs %}

{% docs stg_api__stripe_charges__description %}
An arbitrary string attached to the object. Often useful for displaying to users.
{% enddocs %}

{% docs stg_api__stripe_charges__destination %}
Destination
{% enddocs %}

{% docs stg_api__stripe_charges__failure_code %}
Error code explaining reason for charge failure if available
{% enddocs %}

{% docs stg_api__stripe_charges__failure_message %}
Message to user further explaining reason for charge failure if available.
{% enddocs %}

{% docs stg_api__stripe_charges__network_failure_code %}
network failure code
{% enddocs %}

{% docs stg_api__stripe_charges__outcome_network_status %}
Possible values are approved_by_network, declined_by_network, not_sent_to_network, and reversed_after_approval. 
The value reversed_after_approval indicates the payment was blocked by Stripe after bank authorization, and may temporarily appear as “pending” on a cardholder’s statement.
{% enddocs %}

{% docs stg_api__stripe_charges__outcome_reason %}
An enumerated value providing a more detailed explanation of the outcome’s type. 
Charges blocked by Radar’s default block rule have the value highest_risk_level. 
Charges placed in review by Radar’s default review rule have the value elevated_risk_level. 
Charges authorized, blocked, or placed in review by custom rules have the value rule.
{% enddocs %}

{% docs stg_api__stripe_charges__outcome_risk_level %}
Stripe Radar’s evaluation of the riskiness of the payment. 
Possible values for evaluated payments are normal, elevated, highest. 
For non-card payments, and card-based payments predating the public assignment of risk levels, this field will have the value not_assessed. 
In the event of an error in the evaluation, this field will have the value unknown. 
This field is only available with Radar.
{% enddocs %}

{% docs stg_api__stripe_charges__outcome_seller_message %}
A human-readable description of the outcome type and reason, designed for you (the recipient of the payment), not your customer.
{% enddocs %}

{% docs stg_api__stripe_charges__outcome_type %}
Possible values are authorized, manual_review, issuer_declined, blocked, and invalid
{% enddocs %}

{% docs stg_api__stripe_charges__receipt_email %}
This is the email address that the receipt for this charge was sent to.
{% enddocs %}

{% docs stg_api__stripe_charges__receipt_number %}
This is the transaction number that appears on email receipts sent for this charge. 
This attribute will be null until a receipt has been sent.
{% enddocs %}

{% docs stg_api__stripe_charges__receipt_url %}
This is the URL to view the receipt for this charge. 
The receipt is kept up-to-date to the latest state of the charge, including any refunds. 
If the charge is for an Invoice, the receipt will be stylized as an Invoice receipt.
{% enddocs %}

{% docs stg_api__stripe_charges__statement_descriptor %}
For card charges, use statement_descriptor_suffix instead. 
Otherwise, you can use this value as the complete description of a charge on your customers’ statements. 
Must contain at least one letter, maximum 22 characters.
{% enddocs %}

{% docs stg_api__stripe_charges__statement_descriptor_suffix %}
Provides information about the charge that customers see on their statements. 
Concatenated with the prefix (shortened descriptor) or statement descriptor that’s set on the account to form the complete statement descriptor. 
Maximum 22 characters for the concatenated descriptor.
{% enddocs %}

{% docs stg_api__stripe_charges__status %}
The status of the payment is either succeeded, pending, or failed.
{% enddocs %}

{% docs stg_api__stripe_charges__transfer_group %}
A string that identifies this transaction as part of a group
{% enddocs %}

{% docs stg_api__stripe_charges__charges_order %}
"order"
{% enddocs %}

{% docs stg_api__stripe_charges__amount %}
Amount intended to be collected by this payment. 
A positive integer representing how much to charge in the smallest currency unit (e.g., 100 cents to charge $1.00 or 100 to charge ¥100, a zero-decimal currency). 
The minimum amount is $0.50 US or equivalent in charge currency. 
The amount value supports up to eight digits (e.g., a value of 99999999 for a USD charge of $999,999.99).
{% enddocs %}

{% docs stg_api__stripe_charges__amount_captured %}
Amount in cents captured (can be less than the amount attribute on the charge if a partial capture was made).
{% enddocs %}

{% docs stg_api__stripe_charges__amount_refunded %}
Amount in cents refunded (can be less than the amount attribute on the charge if a partial refund was issued).
{% enddocs %}

{% docs stg_api__stripe_charges__application_fee_amount %}
The amount of the application fee (if any) requested for the charge
{% enddocs %}

{% docs stg_api__stripe_charges__captured %}
If the charge was created without capturing, this Boolean represents whether it is still uncaptured or has since been captured.
{% enddocs %}

{% docs stg_api__stripe_charges__disputed %}
Whether the charge has been disputed.
{% enddocs %}

{% docs stg_api__stripe_charges__livemode %}
Has the value true if the object exists in live mode (production) or the value false if the object exists in test mode.
{% enddocs %}

{% docs stg_api__stripe_charges__on_behalf_of %}
The account (if any) the charge was made on behalf of without triggering an automatic transfer
{% enddocs %}

{% docs stg_api__stripe_charges__paid %}
true if the charge succeeded, or was successfully authorized for later capture.
{% enddocs %}

{% docs stg_api__stripe_charges__refunded %}
Whether the charge has been fully refunded. If the charge is only partially refunded, this attribute will still be false.
{% enddocs %}

{% docs stg_api__stripe_charges__created %}
Timestamp at which the object was created
{% enddocs %}

{% docs stg_api__stripe_charges__billing_details %}
Billing information associated with the payment method at the time of the transaction.
{% enddocs %}

{% docs stg_api__stripe_charges__fraud_details %}
Information on fraud assessments for the charge.
{% enddocs %}

{% docs stg_api__stripe_charges__metadata %}
Set of key-value pairs that you can attach to an object. This can be useful for storing additional information about the object in a structured format.
{% enddocs %}

{% docs stg_api__stripe_charges__payment_method_details %}
Details about the payment method at the time of the transaction.
{% enddocs %}

{% docs stg_api__stripe_charges__refunds %}
A list of refunds that have been applied to the charge.
{% enddocs %}

{% docs stg_api__stripe_charges__shipping %}
Shipping information for the charge.
{% enddocs %}

{% docs stg_api__stripe_charges__source %}
Source details
{% enddocs %}

{% docs stg_api__stripe_charges__transfer_data %}
An optional dictionary including the account to automatically transfer to as part of a destination charge.
{% enddocs %}
