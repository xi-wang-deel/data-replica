# fact_expense_cards_transactions

{% docs fact_expense_cards_transactions__deel_card_tx_id %}
corresponding record id of cards service if employee wallet funding/withdrawal
{% enddocs %}

{% docs fact_expense_cards_transactions__invoice_id %}
corresponding record id of invoice if legal entity wallet funding
{% enddocs %}

{% docs fact_expense_cards_transactions__legal_entity_id %}
id of legal entity associated with the transaction
{% enddocs %}

{% docs fact_expense_cards_transactions__payout_id %}
id of payout/withdrawal to client
{% enddocs %}

{% docs fact_expense_cards_transactions__profile_id %}
Obtained from stg_deel_expense_cards__employees.sql and can be connected to dim_profiles
{% enddocs %}

{% docs fact_expense_cards_transactions__transaction_id %}
System public id
{% enddocs %}

{% docs fact_expense_cards_transactions__amount %}
amount of transaction
{% enddocs %}

{% docs fact_expense_cards_transactions__amount_usd %}
usd equivalent of local amount
{% enddocs %}

{% docs fact_expense_cards_transactions__conversion_rate %}
FX rate applied to compute amount_usd
{% enddocs %}

{% docs fact_expense_cards_transactions__currency %}
currency of transaction
{% enddocs %}

{% docs fact_expense_cards_transactions__status %}
status of transaction
{% enddocs %}

{% docs fact_expense_cards_transactions__transaction_type %}
type of transaction
{% enddocs %}

{% docs fact_expense_cards_transactions__created_at %}
record created_at timestamp
{% enddocs %}

{% docs fact_expense_cards_transactions__updated_at %}
record updated_at timestamp
{% enddocs %}

{% docs fact_expense_cards_transactions___fivetran_synced %}
fivetran connector sync timestamp
{% enddocs %}
