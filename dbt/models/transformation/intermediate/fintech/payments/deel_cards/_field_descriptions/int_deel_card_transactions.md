# int_deel_card_transactions

{% docs int_deel_card_transactions__card_user_id %}
Id of the user this transaction relates to, references to “cards”.“Users”.“id”. Calculated by coalescing the user id from the transaction and the card data being joined
{% enddocs %}

{% docs int_deel_card_transactions__combined_description %}
mcc code combined description
{% enddocs %}

{% docs int_deel_card_transactions__irs_description %}
mcc code irs description
{% enddocs %}

{% docs int_deel_card_transactions__mcc %}
4-digit merchant category code (from NIUM transaction), cast to an integer, and null if the string value is empty.
{% enddocs %}

{% docs int_deel_card_transactions__is_irs_reportable %}
From the mcc code data - whether or not the transaction is irs reportable, according to the mcc code.
{% enddocs %}
