# dim_card

{% docs dim_card__num_approved_transactions %}
Number of approved transactions made to the card
{% enddocs %}

# fact_cards

## temporarily have these docs here. When snapshot stuff is worked out
## can probably use previous definitions from upstream models

{% docs fact_cards__card_transaction_id %}
Primary key
{% enddocs %}

{% docs fact_cards__card_id %}
Link to cards dimension table, we have no information on the card level yet
{% enddocs %}

{% docs fact_cards__contractor_id %}
Link to profile table where profile_type = 'contractor'
{% enddocs %}

{% docs fact_cards__merchant_id %}
Id of the card transaction merchant
{% enddocs %}

{% docs fact_cards__transaction_currency %}
Currency of the transaction
{% enddocs %}

{% docs fact_cards__account_currency %}
Currency of the card account, usually in USD
{% enddocs %}

{% docs fact_cards__type %}
pox_tx is a card transaction, the rest are account transactions
{% enddocs %}

{% docs fact_cards__status %}
approved or declined
{% enddocs %}

{% docs fact_cards__decline_reason %}
Why the transaction was declined
{% enddocs %}

{% docs fact_cards__auth_code %}
Confirmation code
{% enddocs %}

{% docs fact_cards__merchant_country %}
Country of the card transaction merchant
{% enddocs %}

{% docs fact_cards__merchant_city %}
City of the card transaction merchant
{% enddocs %}

{% docs fact_cards__merchant_name %}
Name of the card transaction merchant
{% enddocs %}

{% docs fact_cards__transaction_type %}
digital or in_person
{% enddocs %}

{% docs fact_cards__acquirer_country_code %}
ISO 3166-1 numeric country code of the merchant country
{% enddocs %}

{% docs fact_cards__combined_description %}
MCC description
{% enddocs %}

{% docs fact_cards__irs_description %}
Internal Revenue Service (IRS) description
{% enddocs %}

{% docs fact_cards__transaction_amount %}
Amount of the transaction
{% enddocs %}

{% docs fact_cards__account_amount %}
Amount billed to the card account
{% enddocs %}

{% docs fact_cards__mcc %}
Merchant Category Code (MCC) is a four-digit number listed in ISO 18245 for retail financial services
{% enddocs %}

{% docs fact_cards__is_irs_reportable %}
True/false, does the MCC require the transaction to be reported to the IRS
{% enddocs %}

{% docs fact_cards__created_at %}
When the record was created
{% enddocs %}

{% docs fact_cards__updated_at %}
When the record was last updated
{% enddocs %}

{% docs fact_cards__transaction_at %}
When the card transaction took place
{% enddocs %}


# monthly_cards_costs

{% docs monthly_cards_costs__month %}
Month the cost was incurred
{% enddocs %}

{% docs monthly_cards_costs__contractor_id %}
Link to profile table where profile_type = 'contractor'
{% enddocs %}

{% docs monthly_cards_costs__primary_key %}
Primary surrogate key of month and contractor id
{% enddocs %}

{% docs monthly_cards_costs__amount_usd %}
Total cost in USD
{% enddocs %}
