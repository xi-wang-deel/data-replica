# stg_front_deel__message_recipient

{% docs stg_front_deel_message_recipient__contact_id %}
Contact Table Unique Identifier
{% enddocs %}

{% docs stg_front_deel_message_recipient__message_recipient_account %}
Account receiving the message
{% enddocs %}

{% docs stg_front_deel_message_recipient__message_recipient_role %}
Recipient role, ie: to or from.
{% enddocs %}

{% docs stg_front_deel_message_recipient__message_recipient_index %}
Recipient numerical order for each message
{% enddocs %}

{% docs stg_front_deel_message_recipient__is_deel_recipient %}
Boolean to indicate if the recipient has a Deel email address. This is identified by matching the email address with '%.%@deel.com'
{% enddocs %}

{% docs stg_front_deel_message_recipient__is_legalpad_recipient %}
Boolean to indicate if the recipient has a Legalpad email address. This is identified by matching the email address with '%.%@legalpad.io'
{% enddocs %}

{% docs stg_front_deel_message_recipient__unique_key %}
Unique key of the model (message id, contact id, index)
{% enddocs %}