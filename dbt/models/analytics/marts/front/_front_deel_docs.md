

# front_conversations

{% docs front_conversations__inbound_message_count %}
Number of incoming messages into the conversation.
{% enddocs %}

{% docs front_conversations__outbound_message_count %}
Number of outbound messages from the conversation.
{% enddocs %}

{% docs front_conversations__conversation_initiation_direction %}
Indicates whether the conversation started with an "inbound" or "outbound" message
{% enddocs %}

{% docs front_conversations__last_message_direction %}
Indicates whether the last message sent in the conversation was "inbound" or "outbound"
{% enddocs %}

{% docs front_conversations__last_message_in_conversation_created_at %}
Timestamp that the last message in the conversation was sent
{% enddocs %}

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