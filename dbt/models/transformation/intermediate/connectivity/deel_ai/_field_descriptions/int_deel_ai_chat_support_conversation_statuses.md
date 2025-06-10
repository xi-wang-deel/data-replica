# int_deel_ai_chat_support_conversation_statuses

{% docs int_deel_ai_chat_support_conversation_statuses__ticket_ids %}
Lists the IDs of Zendesk tickets associated with the conversation.
{% enddocs %}

{% docs int_deel_ai_chat_support_conversation_statuses__count_of_zendesk_tickets %}
The total number of Zendesk tickets associated with the conversation.
{% enddocs %}

{% docs int_deel_ai_chat_support_conversation_statuses__chat_support_conversation_status %}
The status of chat support conversation. Can be one of:
- `escalated`: conversation was escalated to a support agent
- `abandoned`: conversation was marked as abandoned after a support clarification request
- `resolved`: conversation was resolved without escalation or abandonment
- `unknown`: non-mapped conversations
{% enddocs %}

{% docs int_deel_ai_chat_support_conversation_statuses__is_escalated_without_ticket %}
Flags if the conversation was escalated to a support agent but no Zendesk ticket was created.
{% enddocs %}

{% docs int_deel_ai_chat_support_conversation_statuses__is_escalated_immediately %}
Flags if the first / second message in the conversation was an escalation request to a support agent.
{% enddocs %}

{% docs int_deel_ai_chat_support_conversation_statuses__is_support_suggested_by_ai %}
Flags if the conversation was suggested by AI to escalate.
{% enddocs %}

{% docs int_deel_ai_chat_support_conversation_statuses__is_support_suggestion_accepted %}
Flags if user accepts the suggestion to escalate to a support agent.
{% enddocs %}

{% docs int_deel_ai_chat_support_conversation_statuses__first_ticket_id %}
Unique ID of the first ticket that the Deel AI conversation is linked to
{% enddocs %}

{% docs int_deel_ai_chat_support_conversation_statuses__first_ticket_created_at %}
Timestamp when the first ticket that the Deel AI conversation is linked to was created. 
{% enddocs %}

{% docs int_deel_ai_chat_support_conversation_statuses__last_message_at %}
Timestamp when the last message in the conversation was sent. Can be used as a proxy for conversation closed.
{% enddocs %}

{% docs int_deel_ai_chat_support_conversation_statuses__is_user_requested_agent_directly %}
True if the user directly requested an agent instead of asking a question
{% enddocs %}