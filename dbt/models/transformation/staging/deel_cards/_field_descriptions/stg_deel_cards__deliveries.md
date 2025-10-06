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
