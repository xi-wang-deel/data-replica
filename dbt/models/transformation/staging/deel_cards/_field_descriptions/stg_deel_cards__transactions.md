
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

{% docs stg_deel_cards__transactions__transaction_group_id %}
Group transactions by a common id.
Used to link new card fee and card delivered fee to the card_transaction_id  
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

{% docs stg_deel_cards__transactions__external_root_tx_id %}
external (uu)id of the root transaction - identical to external_tx_id in case it is a root transaction
{% enddocs %}
