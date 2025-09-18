

# front_messages

{% docs front_messages__first_message_in_conversation %}
Boolean to indicate if the message was the first message in a conversation
{% enddocs %}

{% docs front_messages__first_inbound_message_in_conversation %}
Boolean to indicate if the message was the first inbound message in a conversation (ie. either initiating the conversation or the first inbound reply)
{% enddocs %}

{% docs front_messages__first_outbound_message_in_conversation %}
Boolean to indicate if the message was the first outbound message in a conversation (ie. either initiating the conversation or the first outbound reply)
{% enddocs %}

{% docs front_messages__last_assigned_at %}
For outbound messages: the timestamp when the linked conversation was last assigned to a teammate.
{% enddocs %}

{% docs front_messages__last_assigned_teammate_id %} 
Unique Identifier of the teammate that was last assigned to the linked conversation.
{% enddocs %}

{% docs front_messages__follow_up_message_without_response %} 
Boolean: True if the message is the same direction as the previous message, False if not.
{% enddocs %}

{% docs front_messages__business_hours_since_previous_incoming_message %} 
Hours between the previous incoming message timestamp, and message created timestamp, excluding weekends
{% enddocs %}
