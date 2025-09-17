# int_fintech_intercompany_transactions

{% docs int_fintech_intercompany_transactions__unique_key %}
Surrogate primary key that uniquely identifies one buyer-receiver pairing of an inter-company treasury transfer
{% enddocs %}

{% docs int_fintech_intercompany_transactions__buyer_reconciliation_id %}
Identifier of the Treasury reconciliation record that contains the outgoing (buyer) leg of the transfer
{% enddocs %}

{% docs int_fintech_intercompany_transactions__receiver_reconciliation_id %}
Identifier of the Treasury reconciliation record that contains the incoming (receiver) leg of the transfer
{% enddocs %}

{% docs int_fintech_intercompany_transactions__buyer_tms_transaction_id %}
Primary Treasury Management System (TMS) transaction ID for the buyer leg
{% enddocs %}

{% docs int_fintech_intercompany_transactions__receiver_tms_transaction_id %}
Primary Treasury Management System (TMS) transaction ID for the receiver leg
{% enddocs %}

{% docs int_fintech_intercompany_transactions__buyer_financial_account_id %}
Treasury financial account ID funding the buyer leg
{% enddocs %}

{% docs int_fintech_intercompany_transactions__receiver_financial_account_id %}
Treasury financial account ID receiving the receiver leg
{% enddocs %}

{% docs int_fintech_intercompany_transactions__buyer_account_name %}
Name of the Treasury account funding the buyer leg
{% enddocs %}

{% docs int_fintech_intercompany_transactions__buyer_currency_type %}
Currency type (local, multi-currency, etc.) of the buyer account
{% enddocs %}

{% docs int_fintech_intercompany_transactions__buyer_provider %}
Payment provider used for the buyer leg
{% enddocs %}

{% docs int_fintech_intercompany_transactions__buyer_legal_entity_id %}
Internal legal-entity identifier for the buyer account owner
{% enddocs %}

{% docs int_fintech_intercompany_transactions__receiver_provider %}
Payment provider used for the receiver leg
{% enddocs %}

{% docs int_fintech_intercompany_transactions__receiver_legal_entity_id %}
Internal legal-entity identifier for the receiver account owner
{% enddocs %}

{% docs int_fintech_intercompany_transactions__buyer_currency %}
ISO currency code of the buyer leg
{% enddocs %}

{% docs int_fintech_intercompany_transactions__receiver_currency %}
ISO currency code of the receiver leg
{% enddocs %}

{% docs int_fintech_intercompany_transactions__buyer_amount %}
Gross amount of the buyer leg in its transaction currency
{% enddocs %}

{% docs int_fintech_intercompany_transactions__buyer_amount_usd %}
Buyer-leg amount converted to USD using the live TMS rate
{% enddocs %}

{% docs int_fintech_intercompany_transactions__receiver_amount %}
Gross amount of the receiver leg in its transaction currency
{% enddocs %}

{% docs int_fintech_intercompany_transactions__receiver_amount_usd %}
Receiver-leg amount converted to USD using the live TMS rate
{% enddocs %}

{% docs int_fintech_intercompany_transactions__buyer_fixed_fee_lc %}
Fixed fee charged on the buyer leg in its local currency
{% enddocs %}

{% docs int_fintech_intercompany_transactions__buyer_fixed_fee_usd %}
Buyer-leg fixed fee converted to USD
{% enddocs %}

{% docs int_fintech_intercompany_transactions__receiver_fixed_fee_lc %}
Fixed fee charged on the receiver leg in its local currency
{% enddocs %}

{% docs int_fintech_intercompany_transactions__receiver_fixed_fee_usd %}
Receiver-leg fixed fee converted to USD
{% enddocs %}

{% docs int_fintech_intercompany_transactions__tms_live_rate_buyer_currency_usd %}
TMS live FX rate from buyer currency to USD at the time of the transfer
{% enddocs %}

{% docs int_fintech_intercompany_transactions__tms_live_rate_receiver_currency_usd %}
TMS live FX rate from receiver currency to USD at the time of the transfer
{% enddocs %}

{% docs int_fintech_intercompany_transactions__tms_live_rate_buyer_receiver %}
Implied TMS FX rate between buyer and receiver currencies
{% enddocs %}

{% docs int_fintech_intercompany_transactions__conversion_fx_impact_receiver_lc %}
FX impact of converting buyer funds into receiver currency, expressed in receiver currency
{% enddocs %}

{% docs int_fintech_intercompany_transactions__conversion_fx_impact_receiver_usd %}
FX conversion impact expressed in USD
{% enddocs %}

{% docs int_fintech_intercompany_transactions__recalculated_provider_fx_rate %}
Provider-level FX rate back-calculated from actual cash flows
{% enddocs %}

{% docs int_fintech_intercompany_transactions__total_costs_usd %}
Total cost of the transfer in USD, including fees and FX impacts
{% enddocs %}

{% docs int_fintech_intercompany_transactions__unrec_amount_usd %}
Residual unreconciled amount in USD after deducting fees and FX impacts
{% enddocs %}

{% docs int_fintech_intercompany_transactions__is_wise %}
Flags transfers in which either side uses a Wise (ex-TransferWise) account
{% enddocs %}

{% docs int_fintech_intercompany_transactions__is_currency_buyer_receiver_the_same %}
Indicates whether buyer and receiver legs share the same transaction currency
{% enddocs %}

{% docs int_fintech_intercompany_transactions__is_buyer_multi_transaction %}
True when the buyer leg aggregates more than one underlying TMS transaction
{% enddocs %}

{% docs int_fintech_intercompany_transactions__is_receiver_multi_transaction %}
True when the receiver leg aggregates more than one underlying TMS transaction
{% enddocs %}

{% docs int_fintech_intercompany_transactions__is_buyer_multi_currency_transaction %}
True when the buyer leg contains multiple currencies
{% enddocs %}

{% docs int_fintech_intercompany_transactions__is_receiver_multi_currency_transaction %}
True when the receiver leg contains multiple currencies
{% enddocs %}

{% docs int_fintech_intercompany_transactions__is_buyer_multi_account %}
True when multiple Treasury accounts fund the buyer leg
{% enddocs %}

{% docs int_fintech_intercompany_transactions__is_receiver_multi_account %}
True when multiple Treasury accounts receive the receiver leg
{% enddocs %}

{% docs int_fintech_intercompany_transactions__is_buyer_multi_entity %}
True when multiple legal entities appear on the buyer side
{% enddocs %}

{% docs int_fintech_intercompany_transactions__is_receiver_multi_entity %}
True when multiple legal entities appear on the receiver side
{% enddocs %}

{% docs int_fintech_intercompany_transactions__buyer_created_at %}
Timestamp of the earliest buyer-leg transaction
{% enddocs %}

{% docs int_fintech_intercompany_transactions__receiver_created_at %}
Timestamp of the earliest receiver-leg transaction
{% enddocs %}

{% docs int_fintech_intercompany_transactions__buyer_tms_transaction_id_array %}
Array of all TMS transaction IDs included in the buyer leg
{% enddocs %}

{% docs int_fintech_intercompany_transactions__receiver_tms_transaction_id_array %}
Array of all TMS transaction IDs included in the receiver leg
{% enddocs %}

{% docs int_fintech_intercompany_transactions__buyer_currency_array %}
Array of distinct currencies present in the buyer leg
{% enddocs %}

{% docs int_fintech_intercompany_transactions__receiver_currency_array %}
Array of distinct currencies present in the receiver leg
{% enddocs %}

{% docs int_fintech_intercompany_transactions__buyer_account_name_array %}
Array of Treasury account names funding the buyer leg
{% enddocs %}

{% docs int_fintech_intercompany_transactions__receiver_account_name_array %}
Array of Treasury account names receiving the receiver leg
{% enddocs %}

{% docs int_fintech_intercompany_transactions__buyer_provider_array %}
Array of payment providers involved in the buyer leg
{% enddocs %}

{% docs int_fintech_intercompany_transactions__receiver_provider_array %}
Array of payment providers involved in the receiver leg
{% enddocs %}

{% docs int_fintech_intercompany_transactions__buyer_legal_entity_id_array %}
Array of legal-entity IDs linked to the buyer leg
{% enddocs %}

{% docs int_fintech_intercompany_transactions__receiver_legal_entity_id_array %}
Array of legal-entity IDs linked to the receiver leg
{% enddocs %}

{% docs int_fintech_intercompany_transactions__buyer_financial_account_id_array %}
Array of Treasury financial account IDs funding the buyer leg
{% enddocs %}

{% docs int_fintech_intercompany_transactions__receiver_financial_account_id_array %}
Array of Treasury financial account IDs receiving the receiver leg
{% enddocs %}
