# stg_deel_payments__method

{% docs stg_deel_payments_method__payment_method_id %}
Standard auto incrementing identifier. It's currently referenced in `public.withdraw_method.payload->>deel` column and `public.client_method.payload->>deel`
{% enddocs %}

{% docs stg_deel_payments_method__payment_method_uuid %}
UUID of the method.
{% enddocs %}

{% docs stg_deel_payments_method__payment_method_chain_id %}
Id of the method versions chain. When the method data is edited - new method is created with the same method_chain_id.
{% enddocs %}

{% docs stg_deel_payments_method__status %}
Some providers will need to approve a new method before it can be used. For other providers the method will be created with the APPROVED status.
- NEW: The method has been newly created.
- PENDING: The payment provider has been called and the new method is waiting for callback approval.
- FAILED: The method creation was attempted and failed. This is a terminal state.
- APPROVED: The method creation has been attempted and was successful.
{% enddocs %}

{% docs stg_deel_payments_method__provider %}
Represents the external PSP in which the method belongs. Details in the data column are formatted are stored against the specific payment provider specified.
{% enddocs %}

{% docs stg_deel_payments_method__client_ref %}
The client-side id of the entity the method belongs to. References different external resources depending on client_type:
- CONTRACTOR_V1 - public.profile.id
- CLIENT_V1 - public.profile.id
- EOR_V1 - public.profile.id
- GP_V1 - employment.employees.id
- GP_V2 - public.contract.oid
- HRIS_V1 - public.hris_profiles.id
- PEO_V1 - public.profile.id
- THIRD_PARTY_V1 - used by Payroll team for tax authorities bank details. This is the "entity id" from the tax authorities methods, added by PRMs, and is in the form "third party country"-"third party name". 
- TREASURY_V1 - used by Treasury team for fund transfers between Deel accounts
{% enddocs %}

{% docs stg_deel_payments_method__provider_ref %}
For contractors, the provider ref is unique for the profile id, so there can't be multiple methods. 
For client methods, there can be multiple methods belonging to the same user with the same provider ref.
{% enddocs %}

{% docs stg_deel_payments_method__method_name %}
Name for the method given by the user.
{% enddocs %}

{% docs stg_deel_payments_method__client_type %}
The client type. A (client_type, client_ref) pair represents a unique method owner.
{% enddocs %}

{% docs stg_deel_payments_method__original_name %}
Original name of entity the method belongs to
{% enddocs %}

{% docs stg_deel_payments_method__full_name %}
Full name of entity the method belongs to
{% enddocs %}

{% docs stg_deel_payments_method__address_line_1 %}
First address line of entity the method belongs to
{% enddocs %}

{% docs stg_deel_payments_method__address_line_2 %}
Second address line of entity the method belongs to
{% enddocs %}

{% docs stg_deel_payments_method__city %}
City of entity the method belongs to
{% enddocs %}

{% docs stg_deel_payments_method__postal_code %}
Postal code of entity the method belongs to
{% enddocs %}

{% docs stg_deel_payments_method__province_state %}
Province state of entity the method belongs to
{% enddocs %}

{% docs stg_deel_payments_method__country_code %}
Country code of lead. It is registered as alpha2 country code.
{% enddocs %}

{% docs stg_deel_payments_method__bank_name %}
Name of the bank.
{% enddocs %}

{% docs stg_deel_payments_method__bank_country_code %}
Country code of the bank. It is registered as alpha2 country code.
{% enddocs %}

{% docs stg_deel_payments_method__currency %}
Currency code of the transfer. It is registered in three letters format.
{% enddocs %}

{% docs stg_deel_payments_method__iban %}
Bank IBAN code.
{% enddocs %}

{% docs stg_deel_payments_method__swift_bic %}
Bank SWIFT BIC code.
{% enddocs %}

{% docs stg_deel_payments_method__funds_distribution %}
Percentage of funds distribution between methods (bank accounts) of client/employee.
{% enddocs %}

{% docs stg_deel_payments_method__is_default %}
Represents if the method is selected as preferred.
{% enddocs %}

{% docs stg_deel_payments_method__is_active_version %}
Represents if the method record contains the active version of method data among all method versions with same method_chain_id.
{% enddocs %}

{% docs stg_deel_payments_method__created_at %}
Timestamp when the payments method record was created
{% enddocs %}

{% docs stg_deel_payments_method__updated_at %}
Timestamp when the payments method record was last updated
{% enddocs %}

{% docs stg_deel_payments_method__archived_at %}
Timestamp when the payments method record was archived
{% enddocs %}

{% docs stg_deel_payments_method__deleted_at %}
Timestamp when the payments method record was (soft) deleted
{% enddocs %}

{% docs stg_deel_payments_method__data %}
JSON object with method details. i.e: address, account information. Every method has a "currency" field which is the target currency of the transfer, except for coinbase which has `withdrawalCurrency`. 
The blob is specifically formatted against the provider of the data row, and are not reusable with any other provider options.
{% enddocs %}


# stg_deel_payments__method_validations

{% docs stg_deel_payments__method_validations__payment_method_validation_id %}
Primary key
{% enddocs %}

{% docs stg_deel_payments__method_validations__payment_method_uuid %}
References `payments.method.uuid`
{% enddocs %}

{% docs stg_deel_payments__method_validations__type %}
validation type performed on method: verification, provider, manual
{% enddocs %}

{% docs stg_deel_payments__method_validations__status %}
validation status: failed, successful
{% enddocs %}

{% docs stg_deel_payments__method_validations__verification_category %}
Category for verification type of method validation
{% enddocs %}

{% docs stg_deel_payments__method_validations__verification_status %}
Status for verification type of method validation
{% enddocs %}

{% docs stg_deel_payments__method_validations__verification_score %}
The score relating to how well the beneficiary name and the contractor name match. 0 is not at all and 100 is perfect match.
{% enddocs %}

{% docs stg_deel_payments__method_validations__validated_at %}
timestamp when validation was performed, provided by server
{% enddocs %}

{% docs stg_deel_payments__method_validations__data %}
JSON object containing validation details, e.g., error messages, invalid fields, etc.
{% enddocs %}


# stg_deel_payments__payment

{% docs stg_deel_payments__payment__payment_id %}
Primary key
{% enddocs %}

{% docs stg_deel_payments__payment__client_ref %}
References:
* `public.transaction.id` and `public.withdrawal.internal_tx_id` (i.e. a transaction id)
* or `treasury.transfers.client_ref` when `payments.method.client_type = TREASURY_V1`
* or `payments_admin.payment_request_parts.request_id` when `payments.method.client_type = GP_V2`
{% enddocs %}

{% docs stg_deel_payments__payment__provider_ref %}
An unique payment reference from one of the external providers. External provider transaction ref.
{% enddocs %}

{% docs stg_deel_payments__payment__beneficiary_swift %}
SWIFT beneficiary reference
{% enddocs %}

{% docs stg_deel_payments__payment__intermediary_swift %}
SWIFT intermediary reference
{% enddocs %}

{% docs stg_deel_payments__payment__method_id %}
References the method (from the payments.Method table) the payment was generated with.
{% enddocs %}

{% docs stg_deel_payments__payment__method_uuid %}
References the method (from the payments.Method table) the payment was generated with.
{% enddocs %}

{% docs stg_deel_payments__payment__paysend_global_id %}
UUID provided by Paysend and used for checking the status of the payment.
{% enddocs %}

{% docs stg_deel_payments__payment__jpm_ach_trace_id %}
A trace number is a 15-digit number used to track inbound and outbound ACH transfers.
{% enddocs %}

{% docs stg_deel_payments__payment__status %}
The status of the payment:
* NEW - The payment has been newly created. The payment provider was not called yet.
* PENDING - The payment provider has received the payout request but the payment hasn''t reached its destination yet. The providerRef is set.
* PROCESSING - The payment provider has received the payout request and is now being processed. Only for paypal.
* FAILED - The payment was attempted and failed. This is a terminal state.
* SUCCEEDED - The request has been attempted and was successful.
{% enddocs %}

{% docs stg_deel_payments__payment__provider %}
Represents the external PSP and API in which the payment was made. Examples: 'bts', 'coinbase', 'dlocal', 'jpmorgan', 'payoneer', 'paypal', 'paysend', 'revolut', 'wise'
{% enddocs %}

{% docs stg_deel_payments__payment__currency %}
The currency that the payment was made. Uses ISO-4217 format.
{% enddocs %}

{% docs stg_deel_payments__payment__to_currency %}
Payment fees currency
{% enddocs %}

{% docs stg_deel_payments__payment__fx_rate_currency %}
FX rate for the payment currency to payment fee currency (to_currency)
{% enddocs %}

{% docs stg_deel_payments__payment__settlement_currency %}
The currency that the payment settled in. Uses ISO-4217 format.
Currency Deel actually used for this transaction from Deel account.
{% enddocs %}

{% docs stg_deel_payments__payment__bank_data_currency %}
Bank data currency
{% enddocs %}

{% docs stg_deel_payments__payment__country %}
Country of payment
{% enddocs %}

{% docs stg_deel_payments__payment__legal_type %}
Legal type
{% enddocs %}

{% docs stg_deel_payments__payment__account_type %}
Account type
{% enddocs %}

{% docs stg_deel_payments__payment__payment_type %}
Payment type
{% enddocs %}

{% docs stg_deel_payments__payment__payment_method_aba %}
American banks association
{% enddocs %}

{% docs stg_deel_payments__payment__uetr %}
A Unique End-to-end Transaction Reference is a string of 36 unique characters featured in all payment instruction messages carried over SWIFT.
{% enddocs %}

{% docs stg_deel_payments__payment__amount %}
The amount of money to be transferred in the currency specified by the currency column. Payment amount.
{% enddocs %}

{% docs stg_deel_payments__payment__settlement_amount %}
The total amount that was charged to deel by the provider in the currency specified by the settlement_currency column.
Amount Deel actually used for this transaction from Deel account.
{% enddocs %}

{% docs stg_deel_payments__payment__fees_exchange_fixed %}
Fixed part of fee charged by Deel (revenue)
{% enddocs %}

{% docs stg_deel_payments__payment__fees_exchange_variable %}
Variable part of fee charged by Deel (revenue)
{% enddocs %}

{% docs stg_deel_payments__payment__fees_exchange_total %}
Variable and fixed part of fee charged by Deel (revenue)
{% enddocs %}

{% docs stg_deel_payments__payment__fees_fx_spread %}
Spread charged by Deel (revenue)
{% enddocs %}

{% docs stg_deel_payments__payment__fees_provider_fixed %}
Total fixed fee from the provider
{% enddocs %}

{% docs stg_deel_payments__payment__fees_provider_variable %}
Total variable fee from the provider
{% enddocs %}

{% docs stg_deel_payments__payment__fees_provider_cost_transaction %}
Partial cost charged by bank/PSP to Deel
{% enddocs %}

{% docs stg_deel_payments__payment__fees_provider_cross_border %}
Fee associated with cross border transactions
{% enddocs %}

{% docs stg_deel_payments__payment__fees_user_rate %}
Fx rate used by Deel to operate the transaction (post Fx spread)
{% enddocs %}

{% docs stg_deel_payments__payment__is_error %}
Whether or not the result is an error
{% enddocs %}

{% docs stg_deel_payments__payment__error_message %}
Reason for error
{% enddocs %}

{% docs stg_deel_payments__payment__is_wire %}
Is wire
{% enddocs %}

{% docs stg_deel_payments__payment__created_at %}
Timestamp of when the payment was created
{% enddocs %}

{% docs stg_deel_payments__payment__updated_at %}
Timestamp of when the payment was last updated
{% enddocs %}

{% docs stg_deel_payments__payment__result %}
JSON object with return data from provider payment attempt
{% enddocs %}

{% docs stg_deel_payments__payment__fees %}
JSON object with payment fees. Usually a payout will have 3 sets of fees:
Provider fees: Fees to reflect how much a provider charges deel to perform the payout, for some providers like wise provide an API to calculate the fees, however for the rest we use internal formulas to estimate this.
Exchange fees: Fees taken to perform an exchange between currencies, usually calculated from a flat fee + variable fee.
Fx fees: Usually hidden fees taken to mitigate exchange risk.

* `currency`: Transaction currency matching the `public.transaction.currency`
* `fxSpread`: Total amount in `Payment.fees.currency` to mitigate money exchange risk
* `exchangeFixed`: Total fixed fee in `Payment.fees.currency` taken as exchange fee
* `exchangeVariable`: Total variable fee in `Payment.fees.currency` taken as exchange fee 
* `exchangeTotal`: Sum of `exchangeVariable` + `exchangeFixed`
* `providerFixed`: Total fixed provider fee in `Payment.fees.currency` taken as provider fee
* `providerVariable`: Total variable provider fee in `Payment.fees.currency` taken as provider fee
* `providerTotal`: Sum of `providerFixed` + `providerVariable`
* `providerCostBilledUSD`: Equivalent of provider cost in USD
* `providerCostTransaction`: Equivalent of how much deel was charged for the transaction in `Payment.fees.currency`
{% enddocs %}

{% docs stg_deel_payments__payment__data %}
JSON object with payment details. i.e: address, account information
{% enddocs %}

{% docs stg_deel_payments__payment__exceeded_limits %}
JSON object with exceeded limit data. Exceeded limit is calculated from `PaymentLimits` table.
{% enddocs %}


# stg_deel_payments__transaction

{% docs stg_deel_payments__transaction__payment_transaction_id %}
Primary key
{% enddocs %}

{% docs stg_deel_payments__transaction__provider %}
Represents the external PSP and API in which the payment was made.
{% enddocs %}

{% docs stg_deel_payments__transaction__provider_ref %}
`SENSITIVE` An unique payment reference from one of the external providers.
{% enddocs %}

{% docs stg_deel_payments__transaction__type %}
Direction of a transaction. Can be either OUTGOING or INCOMING. Incoming transactions are used for client payments to reconcile bank transfers with root invoices, OUTGOING transactions can reflect payouts (withdrawals), manual/automated refunds or any payout made via the payment providers portals.
{% enddocs %}

{% docs stg_deel_payments__transaction__account %}
`SENSITIVE` Deel account number used for the specific provider
{% enddocs %}

{% docs stg_deel_payments__transaction__amount %}
The amount of money transferred in the currency specified by the currency column.
{% enddocs %}

{% docs stg_deel_payments__transaction__currency %}
The currency that the payment was made. Uses ISO-4217 format.
{% enddocs %}

{% docs stg_deel_payments__transaction__description %}
`SENSITIVE` Description of a transaction given by a PSP.
{% enddocs %}

{% docs stg_deel_payments__transaction__data %}
Json of transaction details, some useful keys include:
  - data -> 'narrativeText' ->> 'YOUR REF    '
  - data ->> 'transactionRef' as transaction_ref,
  - data -> 'bankReferenceSearchable' ->> 'searchValue'
  - data -> 'bankReferenceSearchable' ->> 'standardValue'
  - data -> 'customerReferenceSearchable' ->> 'searchValue'
  - data -> 'customerReferenceSearchable' ->> 'standardValue'
{% enddocs %}

{% docs stg_deel_payments__transaction__created_at %}
Timestamp when the transaction record was created
{% enddocs %}


# stg_deel_payments__withdrawal_notification

{% docs stg_deel_payments__withdrawal_notification__withdrawal_notification_id %}
Primary key
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__payment_id %}
Integer id reference for Payments table.
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__external_ref %}
Before the payment is COMPLETED this column references to the external payment reference. 
After the withdrawal is COMPLETED it references the same payment_id row in Payments table.
External withdrawal reference.
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__provider %}
The provider in which the withdrawal was made. Examples: 'bts', 'dlocal', 'jpmorgan', 'revolut', 'wise'
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__notification_type %}
The withdrawal notification type:
* UPDATE - Payment provider submitted a payment update, usually the status.
* RFI - Payment provider is requesting additional documents from the recipient to execute the payout.
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__ops_review_status %}
The status of the payment:
* PENDING - The notification is waiting for fintech ops action.
* IN_PROGRESS - The notification being investigated by fintech ops.
* COMPLETED - The notification was handled by fintech ops.
* SKIPPED - The notification was skipped by fintech ops.
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__notes %}
Deprecated column. Was never used - Notes regarding the withdrawal notification
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__rfi_type %}
used in pair with notification_type = RFI
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__payment_status %}
Updated status of the linked payment, used with status_updates
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__payment_type %}
Used to specify payment type, depends on notification_type value.
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__provider_delay_duration %}
Delay duration from the provider
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__is_known_error %}
True/False
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__eta_at %}
Timestamp of the ETA
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__completed_at %}
Default field for action completed, null in this table
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__created_at %}
Timestamp when the withdrawal notification record was created
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__updated_at %}
Timestamp when the withdrawal notification record was last updated
{% enddocs %}

{% docs stg_deel_payments__withdrawal_notification__data %}
JSON object with provider withdrawal attempt response data.
{% enddocs %}


# stg_deel_payments__provider_settings

{% docs stg_deel_payments__provider_settings__provider_settings_id %}
Primary key
{% enddocs %}

{% docs stg_deel_payments__provider_settings__provider_settings_uuid %}
system public id
{% enddocs %}

{% docs stg_deel_payments__provider_settings__country %}
country where setting applies. If null, setting applies to all countries
{% enddocs %}

{% docs stg_deel_payments__provider_settings__currency %}
currency for which setting applies (either monetary or crypto). If null, setting applies to all currencies
{% enddocs %}

{% docs stg_deel_payments__provider_settings__provider %}
payment provider
{% enddocs %}

{% docs stg_deel_payments__provider_settings__type %}
type of setting, such as SLA, Cut Off, etc.
{% enddocs %}

{% docs stg_deel_payments__provider_settings__value %}
value of setting, such as P2D for SLA, 12:00 for Cut Off, etc.
{% enddocs %}

{% docs stg_deel_payments__provider_settings__label %}
custom label of setting, e.g., ‘Within 24 hours’ for SLA
{% enddocs %}

{% docs stg_deel_payments__provider_settings__created_at %}
Timestamp when the provider setting record was created
{% enddocs %}

{% docs stg_deel_payments__provider_settings__updated_at %}
Timestamp when the provider setting record was last updated
{% enddocs %}
