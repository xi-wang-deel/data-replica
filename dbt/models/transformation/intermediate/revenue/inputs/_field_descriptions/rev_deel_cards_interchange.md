# rev_deel_cards_interchange

{% docs rev_deel_cards_interchange__unique_key %}
Primary key made by transaction_id, team_id and amount  
{% enddocs %}

{% docs rev_deel_cards_interchange__transaction_id %}
Card transaction ID coming from transactions table 
{% enddocs %}

{% docs rev_deel_cards_interchange__profile_id %}
Profile ID associated with the transaction 
{% enddocs %}

{% docs rev_deel_cards_interchange__card_id %}
Card ID that was the source of this transaction  
{% enddocs %}

{% docs rev_deel_cards_interchange__team_id %}
Team ID associated with the card ID
{% enddocs %}

{% docs rev_deel_cards_interchange__created_at %}
Timestamp of the creation of this transaction 
{% enddocs %}

{% docs rev_deel_cards_interchange__card_issuer %}
Company responsible for issuing this card. They are Airwallex or Nium
{% enddocs %}

{% docs rev_deel_cards_interchange__total_transaction_amount_usd %}
Total amount of the transaction in the original currency in USD  
{% enddocs %}

{% docs rev_deel_cards_interchange__total_transaction_amount %}
Total amount of the transaction in the original currency 
{% enddocs %}

{% docs rev_deel_cards_interchange__currency %}
Original currency of the transaction
{% enddocs %}

{% docs rev_deel_cards_interchange__fx_rate %}
FX Rate associated with this transaction to transform it to USD 
{% enddocs %}

{% docs rev_deel_cards_interchange__refunded_amount_usd %}
Amount in USD of refunds associated on this transaction 
{% enddocs %}

{% docs rev_deel_cards_interchange__refunded_amount %}
Amount in the original currency of refunds associated on this transaction 
{% enddocs %}

{% docs rev_deel_cards_interchange__refunded_currency %}
Currency where the refund happened
{% enddocs %}

{% docs rev_deel_cards_interchange__total_interchange_usd %}
Total amount of interchange of this transaction that will be the source of revenue converted to USD  
{% enddocs %}

{% docs rev_deel_cards_interchange__amount_usd %}
Total amount of interchange of this transaction that will be the source of revenue converted to USD split by teams
{% enddocs %}

{% docs rev_deel_cards_interchange__amount %}
Total amount of interchange of this transaction that will be the source of revenue in the original currency split by teams
{% enddocs %}