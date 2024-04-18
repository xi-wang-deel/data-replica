# stg_deel_cards__balances

{% docs stg_deel_cards__balances__card_balance_id %}
Primary key
{% enddocs %}

{% docs stg_deel_cards__balances__card_user_id %}
Id of user, references deelcards.users.id
{% enddocs %}

{% docs stg_deel_cards__balances__holder %}
Provider where the user has the balance
{% enddocs %}

{% docs stg_deel_cards__balances__balance %}
Wallet balance of the user
{% enddocs %}

{% docs stg_deel_cards__balances___fivetran_deleted %}
Whether or not the record has been deleted according to Fivetran
{% enddocs %}

{% docs stg_deel_cards__balances__created_at %}
When the balance record was created
{% enddocs %}

{% docs stg_deel_cards__balances__updated_at %}
When the balance record was last updated
{% enddocs %}

{% docs stg_deel_cards__balances__deleted_at %}
When the balance record was deleted
{% enddocs %}

{% docs stg_deel_cards__balances___fivetran_synced %}
When the record was synced in Fivetran
{% enddocs %}


# stg_deel_cards__users

{% docs stg_deel_cards__users__card_user_id %}
Primary key
{% enddocs %}

{% docs stg_deel_cards__users__contractor_id %}
References to deel.profile.id
{% enddocs %}

{% docs stg_deel_cards__users__service_id %}
Id of the service id. Used to differentiate between application environments. Originally the production database was used across environments like demo and dev, however this is no longer the case and production database needs to clean up dev/demo data as it’s no longer used, references to cards.services.id.
{% enddocs %}

{% docs stg_deel_cards__users__billing_address_id %}
Id of the billing address of the user, references to cards.addresses.id
{% enddocs %}

{% docs stg_deel_cards__users__delivery_address_id %}
Id of the delivery address of the user, references to cards.addresses.id
{% enddocs %}

{% docs stg_deel_cards__users__customer_hash_id %}
Related to external card service providers. This is the customer hash id for NIUM.
{% enddocs %}

{% docs stg_deel_cards__users__first_name %}
First name of the user
{% enddocs %}

{% docs stg_deel_cards__users__last_name %}
Last name of the user
{% enddocs %}

{% docs stg_deel_cards__users__nationality %}
2-letter ISO Alpha-2 country code denoting the customer’s citizenship
{% enddocs %}

{% docs stg_deel_cards__users__email %}
Email of the user as the external provider (e.g NIUM) stores it in their system and ours mirrors their data
{% enddocs %}

{% docs stg_deel_cards__users__mobile %}
For NIUM this mobile does not have the country code as they separate this in their db and ours mirrors their data
{% enddocs %}

{% docs stg_deel_cards__users__country_code %}
2-letter ISO Alpha-2 country code denoting the country prefix code to the customer’s mobile number
{% enddocs %}

{% docs stg_deel_cards__users__compliance_status %}
Related to external card service providers. This is the NIUM compliance status.
{% enddocs %}

{% docs stg_deel_cards__users__is_active %}
If the user is active
{% enddocs %}

{% docs stg_deel_cards__users__is_verified %}
If the user is verified
{% enddocs %}

{% docs stg_deel_cards__users___fivetran_deleted %}
Whether or not the record is deleted according to Fivetran
{% enddocs %}

{% docs stg_deel_cards__users__date_of_birth %}
Date of birth of the user, for NIUM the minimum customer age should be 18 years (need to discuss with your NIUM account manager for any special use-cases)
{% enddocs %}

{% docs stg_deel_cards__users__created_at %}
When the record was created
{% enddocs %}

{% docs stg_deel_cards__users__updated_at %}
When the record was last updated
{% enddocs %}

{% docs stg_deel_cards__users__deleted_at %}
When the record was deleted
{% enddocs %}

{% docs stg_deel_cards__users___fivetran_synced %}
When the record was synced in Fivetran
{% enddocs %}


# stg_deel_cards__card_issuers 

{% docs stg_deel_cards__card_issuers__card_issuer_id %}
Primary key
{% enddocs %}

{% docs stg_deel_cards__card_issuers__issuer %}
Card issuer.
E.g. NIUM, AWX, etc
{% enddocs %}

{% docs stg_deel_cards__card_issuers__issuer_account %}
Card issuer account.
E.g. DEFAULT, US, CA, etc
{% enddocs %}

{% docs stg_deel_cards__card_issuers__created_at %}
Timestamp when the card issuer record was created
{% enddocs %}

{% docs stg_deel_cards__card_issuers__updated_at %}
Timestamp when the card issuer record was last updated
{% enddocs %}


# stg_deel_cards__deliveries 

{% docs stg_deel_cards__deliveries__delivery_id %}
Primary key
{% enddocs %}

{% docs stg_deel_cards__deliveries__card_id %}
ID of the card that has been delivered
{% enddocs %}

{% docs stg_deel_cards__deliveries__recipient_id %}
ID of the user that received the card, references to "cards"."Users"."id"
{% enddocs %}

{% docs stg_deel_cards__deliveries__delivery_address_id %}
ID of the address the card was delivered to, references to "cards"."Addresses"."id"
{% enddocs %}

{% docs stg_deel_cards__deliveries__carrier %}
Carrier (delivery provider) name, provided by delivery service (ShipHero)
{% enddocs %}

{% docs stg_deel_cards__deliveries__tracking_number %}
Card delivery tracking number, provided by delivery service (ShipHero)
{% enddocs %}

{% docs stg_deel_cards__deliveries__is_sent %}
If the card has been sent
{% enddocs %}

{% docs stg_deel_cards__deliveries__is_delivered %}
If the card has been delivered
{% enddocs %}

{% docs stg_deel_cards__deliveries__order_date %}
When the order to deliver the card was made
{% enddocs %}

{% docs stg_deel_cards__deliveries__sent_at %}
When the card was sent
{% enddocs %}

{% docs stg_deel_cards__deliveries__created_at %}
When the record was created
{% enddocs %}

{% docs stg_deel_cards__deliveries__updated_at %}
When the record was last updated
{% enddocs %}

{% docs stg_deel_cards__deliveries__deleted_at %}
When the record was deleted
{% enddocs %}


# stg_deel_cards__transactions

{% docs stg_deel_cards__transactions__transaction_id %}
Primary key
{% enddocs %}

{% docs stg_deel_cards__transactions__card_card_id %}
Id of the card this transaction relates to, references to “cards”.“Cards”.“id”
{% enddocs %}

{% docs stg_deel_cards__transactions__card_user_id %}
Id of the user this transaction relates to, references to “cards”.“Users”.“id”
{% enddocs %}

{% docs stg_deel_cards__transactions__merchant_id %}
External merchant id reference provided by the card provider
{% enddocs %}

{% docs stg_deel_cards__transactions__terminal_id %}
Terminal id (from NIUM transaction)
{% enddocs %}

{% docs stg_deel_cards__transactions__card_issuer_id %}
For card transactions, identify if issuer is NIUM (1) or Airwallex (2)
{% enddocs %}

{% docs stg_deel_cards__transactions__transaction_currency %}
Currency which the transaction was made
{% enddocs %}

{% docs stg_deel_cards__transactions__merchant_name %}
Name of the merchant where the transaction was made (e.g a store name)
{% enddocs %}

{% docs stg_deel_cards__transactions__status %}
Lower case of status of the transaction - Currently there is 3 status - APPROVED - DECLINED (which is set with declineReason, e.g: insufficient funds) - PENDING (not used)
{% enddocs %}

{% docs stg_deel_cards__transactions__decline_reason %}
The reason of declination if the transaction was declined
{% enddocs %}

{% docs stg_deel_cards__transactions__type %}
Lower case of type of transaction - POS_TX (point of sale transaction) is used for most webhook templates - WITHDRAWAL is used when the user withdrawals balance from their wallet - DEPOSIT is used when the user add funds to their wallet - FEE is used for fee transactions that are created when exchanging currencies or funding the wallet - FEE_REFUND is used for refunds of FEE transactions - REFUND is used for transactions of reversals/charge-backs - SETTLEMENT_CREDIT is used for transactions of credit settlement - SETTLEMENT_DEBIT is used for transaction of debit settlement - PROVIDER_FEE is used for provider fee deducted transactions - PROVIDER_FEE_REFUND is for refunds of PROVIDER_FEE transactions - SETTLEMENT_DIRECT_DEBIT is used for settlement direct debit transactions - SETTLEMENT_DIRECT_REFUND is used for reversal of a settlement direct debit transaction
{% enddocs %}

{% docs stg_deel_cards__transactions__ref %}
External reference of the transaction, for NIUM it matches the systemReferenceNumber
{% enddocs %}

{% docs stg_deel_cards__transactions__account_currency %}
Wallet currency for the actual amount added/deducted to the balance, only USD is being used
{% enddocs %}

{% docs stg_deel_cards__transactions__merchant_city %}
City name of the merchant
{% enddocs %}

{% docs stg_deel_cards__transactions__merchant_country %}
Merchant two letter country code
{% enddocs %}

{% docs stg_deel_cards__transactions__auth_code %}
External identifier for the transaction, it is not unique as some merchants issue multiple charges/refunds with the same auth code, however for NIUM it is the only column so far we can use to externally identify the transaction
{% enddocs %}

{% docs stg_deel_cards__transactions__original_authorization_code %}
This field contains the authorization code of the original transaction in case of reversal. Usually used to identify the original charge for subsequent charges/refunds, it is not always set by the card provider
{% enddocs %}

{% docs stg_deel_cards__transactions__retrieval_reference_number %}
Contains the 12 digit number that is used with other data elements as a key to identify and track all messages related to a given customer transaction (from NIUM transaction)
{% enddocs %}

{% docs stg_deel_cards__transactions__pos_entry_capability_code %}
Provides information about the terminal used at the point of service (from NIUM transaction)
{% enddocs %}

{% docs stg_deel_cards__transactions__pos_condition_code %}
Describes the condition under which the transaction takes place at the point of service (from NIUM transaction: 00 - Normal transaction, 01 - Cardholder not present, 03 - Merchant suspicious, 08 - Mail/telephone order, 51 - Account Verification Message(AVM), 55 - ICC Capable Branch ATM, 59 - Electronic Commerce, 90 - Recurring Payment)
{% enddocs %}

{% docs stg_deel_cards__transactions__acquiring_institution_code %}
The acquiring institution code that identifies the financial institution acting as the acquirer of the transaction (from NIUM transaction)
{% enddocs %}

{% docs stg_deel_cards__transactions__acquirer_country_code %}
Country code of the acquirer (from NIUM transaction)
{% enddocs %}

{% docs stg_deel_cards__transactions__transaction_type %}
Coarse-grained transaction type, based on pos_condition_code: digital or in person
{% enddocs %}

{% docs stg_deel_cards__transactions__mcc %}
4-digit merchant category code (from NIUM transaction)
{% enddocs %}

{% docs stg_deel_cards__transactions__transaction_amount %}
Transaction’s amount in “cards”.“Transactions”.“transactionCurrency”
{% enddocs %}

{% docs stg_deel_cards__transactions__account_amount %}
Transaction amount in the wallet currency, currently only USD is being used and transactions billed in SGD are exchanged to USD before saving, the currency is specified by “cards”.“Transactions”.“accountCurrency”
{% enddocs %}

{% docs stg_deel_cards__transactions__transaction_at %}
When the transaction was made
{% enddocs %}

{% docs stg_deel_cards__transactions__created_at %}
When the record was created
{% enddocs %}

{% docs stg_deel_cards__transactions__updated_at %}
When the record was last updated
{% enddocs %}

{% docs stg_deel_cards__transactions__deleted_at %}
When the record was deleted
{% enddocs %}

{% docs stg_deel_cards__transactions__api_transaction %}
Full JSON object from external provider (e.g: NIUM) transaction response
{% enddocs %}


# stg_deel_cards__addresses

{% docs stg_deel_cards__addresses__address_id %}
Primary key
{% enddocs %}

{% docs stg_deel_cards__addresses__country %}
2-letter ISO Alpha-2 country code
{% enddocs %}

{% docs stg_deel_cards__addresses__zip_code %}
Zip code of the address
{% enddocs %}

{% docs stg_deel_cards__addresses__address1 %}
Used for street name and number
{% enddocs %}

{% docs stg_deel_cards__addresses__address2 %}
Used for the apartment, suite, unit number, or other address designation that is not part of the physical address
{% enddocs %}

{% docs stg_deel_cards__addresses__city %}
Name of the city
{% enddocs %}

{% docs stg_deel_cards__addresses__state %}
Name of the state
{% enddocs %}

{% docs stg_deel_cards__addresses___fivetran_deleted %}
Whether or not the record is deleted according to Fivetran
{% enddocs %}

{% docs stg_deel_cards__addresses__created_at %}
When the record was created
{% enddocs %}

{% docs stg_deel_cards__addresses__updated_at %}
When the record was last updated
{% enddocs %}

{% docs stg_deel_cards__addresses__deleted_at %}
When the record was deleted
{% enddocs %}

{% docs stg_deel_cards__addresses___fivetran_synced %}
When the record was synced via Fivetran
{% enddocs %}


# stg_deel_cards__replacement_cards 

{% docs stg_deel_cards__replacement_cards__replacement_card_id %}
Primary key
{% enddocs %}

{% docs stg_deel_cards__replacement_cards__original_card_id %}
ID of original card that is replaced by virtual and/or physical replacement card(s)
{% enddocs %}

{% docs stg_deel_cards__replacement_cards__virtual_replacement_card_id %}
ID of virtual card that replaced original card
{% enddocs %}

{% docs stg_deel_cards__replacement_cards__physical_replacement_card_id %}
ID of physical card that replaced original card
{% enddocs %}

{% docs stg_deel_cards__replacement_cards__physical_replacement_card_offer_rejected_at %}
Date when user rejected offer to replace original card for physical card
{% enddocs %}

{% docs stg_deel_cards__replacement_cards__created_at %}
When the record was created
{% enddocs %}

{% docs stg_deel_cards__replacement_cards__updated_at %}
When the record was last updated
{% enddocs %}

{% docs stg_deel_cards__replacement_cards__deleted_at %}
It will always be `NULL` as Data introduced it into the snapshot. The source has no such field.
{% enddocs %}


# stg_deel_cards__cards 

{% docs stg_deel_cards__cards__card_id %}
Primary key
{% enddocs %}

{% docs stg_deel_cards__cards__card_user_id %}
Id of the user that owns the card, references to “cards”.“Users”.“id”
{% enddocs %}

{% docs stg_deel_cards__cards__external_card_id %}
Id of the card in the external provider, physical cards for NIUM are created without an external id since deel ships generic cards that are not attached to any user (they do not have any names on it) once an user receives it the card is attached to the user with the activation code received in the box, at this point the external id is set
{% enddocs %}

{% docs stg_deel_cards__cards__logo_id %}
Specific column for the NIUM provider, usually all issued cards are tied to a “bucket”, deel might have multiple buckets but currently it is only allowed to use one (logoId=100) previously all cards were tied to the bucket 101 which were migrated to new cards and the old ones were terminated, some legacy rows did not track the logo id of the card, which is why the column might be null
{% enddocs %}

{% docs stg_deel_cards__cards__delivery_address_id %}
Address referencing where a physical card will/was delivered, references to “cards”.“Addresses”.“id”
{% enddocs %}

{% docs stg_deel_cards__cards__issuer %}
External provider that issued the card
{% enddocs %}

{% docs stg_deel_cards__cards__name %}
Name of the card
{% enddocs %}

{% docs stg_deel_cards__cards__pin %}
Numeric string used for security before using the card (e.g for paying), can have different requirements of the length (4 or 6) depending on the country, but we allow only 6
{% enddocs %}

{% docs stg_deel_cards__cards__type %}
Type of the card (physical or virtual)
{% enddocs %}

{% docs stg_deel_cards__cards__last_4 %}
Last 4 digits of the card. Null when last4 = '----' or last4 = '****'
{% enddocs %}

{% docs stg_deel_cards__cards__is_active %}
If the card is active, all physical card status is always INACTIVE during card creation, and you need to allow your cardholder to activate their card
{% enddocs %}

{% docs stg_deel_cards__cards__is_blocked %}
If the card is blocked
{% enddocs %}

{% docs stg_deel_cards__cards___fivetran_deleted %}
Whether or not the record is deleted according to Fivetran
{% enddocs %}

{% docs stg_deel_cards__cards__expiration_date %}
When the card expires
{% enddocs %}

{% docs stg_deel_cards__cards__termination_date %}
When the card has been terminated
{% enddocs %}

{% docs stg_deel_cards__cards__created_at %}
When the record was created
{% enddocs %}

{% docs stg_deel_cards__cards__updated_at %}
When the record was last updated
{% enddocs %}

{% docs stg_deel_cards__cards__deleted_at %}
When the record was deleted
{% enddocs %}

{% docs stg_deel_cards__cards___fivetran_synced %}
When the record was synced in Fivetran
{% enddocs %}

{% docs stg_deel_cards__cards__card_issuer %}
Identifies if issuer is NIUM (1) or Airwallex (2)
{% enddocs %}


# stg_deel_cards__fees

{% docs stg_deel_cards__fees__fee_id %}
Primary key
{% enddocs %}

{% docs stg_deel_cards__fees__card_id %}
Id of the card that the fee is related, references to “cards”.“Cards”.“id”
{% enddocs %}

{% docs stg_deel_cards__fees__description %}
Description of the fee
{% enddocs %}

{% docs stg_deel_cards__fees__currency %}
Currency of the fee
{% enddocs %}

{% docs stg_deel_cards__fees__amount %}
Amount of the fee
{% enddocs %}

{% docs stg_deel_cards__fees__is_paid %}
If the fee is paid
{% enddocs %}

{% docs stg_deel_cards__fees__payment_date %}
When the payment was made
{% enddocs %}

{% docs stg_deel_cards__fees__created_at %}
When the record was created
{% enddocs %}

{% docs stg_deel_cards__fees__updated_at %}
When the record was last updated
{% enddocs %}

{% docs stg_deel_cards__fees__deleted_at %}
When the record was deleted
{% enddocs %}

{% docs stg_deel_cards__fees___fivetran_synced %}
When the record was synced in Fivetran
{% enddocs %}


# stg_deel_cards__request_for_informations


{% docs stg_deel_cards__request_for_informations__card_rfi_id %}
Primary key
{% enddocs %}

{% docs stg_deel_cards__request_for_informations__card_user_id %}
ID of the user which the information is asked, references to “cards”.“Users”.“id”
{% enddocs %}

{% docs stg_deel_cards__request_for_informations__external_id %}
The id of the RFI in the external provider (a.k.a rfiHashId for NIUM)
{% enddocs %}

{% docs stg_deel_cards__request_for_informations__external_service %}
External service asking for the information
{% enddocs %}

{% docs stg_deel_cards__request_for_informations__type %}
Type of information (document, data…)
{% enddocs %}

{% docs stg_deel_cards__request_for_informations__description %}
Short description of the field which the information is needed
{% enddocs %}

{% docs stg_deel_cards__request_for_informations__remarks %}
Explains why the request for information was created (e.g: Expired passport, document image not legible)
{% enddocs %}

{% docs stg_deel_cards__request_for_informations__is_mandatory %}
If the information is mandatory
{% enddocs %}

{% docs stg_deel_cards__request_for_informations__is_provided %}
If the information has been provided
{% enddocs %}

{% docs stg_deel_cards__request_for_informations___fivetran_deleted %}
Whether or not the record has been deleted according to Fivetran
{% enddocs %}

{% docs stg_deel_cards__request_for_informations__created_at %}
When the record was created
{% enddocs %}

{% docs stg_deel_cards__request_for_informations__updated_at %}
When the record was last updated
{% enddocs %}

{% docs stg_deel_cards__request_for_informations__deleted_at %}
When the record was deleted
{% enddocs %}

{% docs stg_deel_cards__request_for_informations___fivetran_synced %}
When the record was synced via Fivetran
{% enddocs %}
