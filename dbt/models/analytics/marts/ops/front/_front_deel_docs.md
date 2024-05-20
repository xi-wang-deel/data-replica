

# front_conversations

{% docs front_conversations__most_frequent_message_author_id %}
Unique Identifier of the teammate who sent the most messages in the conversation.
{% enddocs %}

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

{% docs front_conversations__first_sla_breach_tag_at %}
Timestamp that the conversation first had an "SLA Breach" tag added
{% enddocs %}

{% docs front_conversations__first_sla_warning_tag_at %}
Timestamp that the conversation first had an "SLA Warning" tag added
{% enddocs %}

{% docs front_conversations__has_sla_breach_tag %}
Boolean: True if the conversation has had an "SLA Breach" tag added, False if not
{% enddocs %}

{% docs front_conversations__has_sla_warning_tag %}
Boolean: True if the conversation has had an "SLA Warning" tag added, False if not
{% enddocs %}

{% docs front_conversations__has_sla_applies_tag %}
Boolean: True if the conversation has had an "SLA Applies" tag added, False if not
{% enddocs %}

{% docs front_conversations__sla_applies_tag_count %}
Number of times the "SLA Applies" tag has been applied to the conversation
{% enddocs %}

{% docs front_conversations__sla_breach_tag_count %}
Number of times the "SLA Breach" tag has been applied to the conversation
{% enddocs %}

{% docs front_conversations__sla_warning_tag_count %}
Number of times the "SLA Warning" tag has been applied to the conversation
{% enddocs %}

{% docs front_conversations__visa_types %}
List of visa types handled in the conversation.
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

# front_onboarding_cases
{% docs front_onboarding_cases__inbound_message_count %} 
Number of inbound messages in the onboarding case
{% enddocs %}

{% docs front_onboarding_cases__outbound_message_count %} 
Number of outbound messages in the onboarding case
{% enddocs %}

{% docs front_onboarding_cases__business_hours_onboarding_case_open_to_closed %} 
Hours between the first and last message in the onboarding case, excluding weekends
{% enddocs %}

{% docs front_onboarding_cases__is_onboarding_case_closed %} 
Boolean to indicate if the onboarding case is closed (the 'closing' message has been sent)
{% enddocs %}

{% docs front_onboarding_cases__onboarding_case_opened_at %} 
Timestamp of when the onboarding case was opened (ie. the first message was sent)
{% enddocs %}

{% docs front_onboarding_cases__onboarding_case_closed_at %} 
Timestamp of when the onboarding case was closed (ie. the last message was sent)
{% enddocs %}