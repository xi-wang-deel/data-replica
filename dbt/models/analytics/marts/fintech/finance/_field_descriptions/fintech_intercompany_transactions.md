
## intercompany_transactions

{% docs treasury_intercompany_transactions__intercompany_transaction_id %}
surrogate key for intercompany id - this is made up of buyer.buyer_tms_transaction_id', 'reciever.receiver_tms_transaction_id','buyer.created_at
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_tms_transaction_id %}
financial transaction id from buyer side of transactions
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_tms_transaction_id %}
financial transaction id from receiver side of transactions
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_account_no %}
buyer account number
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_account_no %}
receiver account number
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_account_name %}
buyer side account name
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_account %}
buyer account
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_description %}
description of transaction from buyer side
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_account_name %}
receiver side account name
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_account %}
receiver account
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_description %}
description of transaction from receiver side
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_currency %}
currency from buyer side
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_currency %}
currency from receiver side
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_amount %}
buyer amount
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_amount_usd %}
buyer amount in USD
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_counter_party_amount %}

{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_amount %}
receiver amount
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_amount_usd %}
recevier amount in USD
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_fixed_fee %}
buyer side transaction fee
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_provider_rate %}
buyer side provider rate
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_market_fx_rate %}
market FX rate from buyer side
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_fixed_fee %}
receiver side transaction fee
{% enddocs %}

{% docs treasury_intercompany_transactions__fintech_reconciliation %}
(gap between payments INCOMING and OUTGOING in USD) - (total costs) - (accounting FX impact in USD)
{% enddocs %}

{% docs treasury_intercompany_transactions__conversion_fx_impact_lc %}

{% enddocs %}

{% docs treasury_intercompany_transactions__total_costs_lc %}
FX conversion impact + buyer transaction fee in local currency
{% enddocs %}

{% docs treasury_intercompany_transactions__accounting_fx_impact_usd %}
FX conversion impact + buyer transaction fee in USD
{% enddocs %}

{% docs treasury_intercompany_transactions__gap_between_in_and_out_usd %}
difference between buyer amount in USD and receiver amount in USD
{% enddocs %}

{% docs treasury_intercompany_transactions__total_costs %}
FX conversion impact + buyer transaction fee
{% enddocs %}

{% docs treasury_intercompany_transactions__bool_is_currency_buyer_receiver_the_same %}
boolean to indicate whether buyer currency and receiver currency
{% enddocs %}

{% docs treasury_intercompany_transactions__created_at %}
created at date
{% enddocs %}

{% docs treasury_intercompany_transactions__is_wise %}
is_wise boolean to indicate whether transaction belongs to a primary account
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_provider %}
provider name from buyer side of transaction
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_provider %}
provider name from receiver side of transaction
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_legal_entity_id %}
buyer side legal entity id
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_display_name %}
buyer's side display name 
{% enddocs %}

{% docs treasury_intercompany_transactions__buyer_name %}
buyer's side legal entity name
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_legal_entity_id %}
receiver side legal entity id
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_display_name %}
receiver side display name 
{% enddocs %}

{% docs treasury_intercompany_transactions__receiver_name %}
receiver side legal entity name 
{% enddocs %}
