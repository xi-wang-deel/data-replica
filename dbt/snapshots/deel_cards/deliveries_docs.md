{% docs deel_cards_deliveries__id %}
Primary key
{% enddocs %}

{% docs deel_cards_deliveries__order_date %}
When the order to deliver the card was made
{% enddocs %}

{% docs deel_cards_deliveries__sent %}
If the card has been sent
{% enddocs %}

{% docs deel_cards_deliveries__delivered %}
If the card has been delivered
{% enddocs %}

{% docs deel_cards_deliveries__recipient_id %}
ID of the user that received the card, references to "cards"."Users"."id"
{% enddocs %}

{% docs deel_cards_deliveries__delivery_address_id %}
ID of the address the card was delivered to, references to "cards"."Addresses"."id"
{% enddocs %}

{% docs deel_cards_deliveries__card_id %}
ID of the card that has been delivered
{% enddocs %}

{% docs deel_cards_deliveries__created_at %}
{% enddocs %}

{% docs deel_cards_deliveries__updated_at %}
{% enddocs %}

{% docs deel_cards_deliveries__deleted_at %}
{% enddocs %}

{% docs deel_cards_deliveries__sent_at %}
When the card was sent
{% enddocs %}

{% docs deel_cards_deliveries__carrier %}
Carrier (delivery provider) name, provided by delivery service (ShipHero)
{% enddocs %}

{% docs deel_cards_deliveries__tracking_number %}
Card delivery tracking number, provided by delivery service (ShipHero)
{% enddocs %}

