

# int_front_deel__conversation

{% docs int_front_deel_conversation__conversation_inbox_names %}
List of the inboxes this conversation was sent to. Excludes personal inboxes.
{% enddocs %}

{% docs int_front_deel_conversation__conversation_inbox_sender_accounts %}
List of the email addresses linked to the conversation inboxes. Excludes personal inboxes
{% enddocs %}

{% docs int_front_deel_conversation__conversation_tag_names %}
List of the tags attached to this conversation
{% enddocs %}

# int_front_deel__messages

{% docs int_front_deel_messages__attachment_count %}
Number of attachments added to the message
{% enddocs %}

{% docs int_front_deel_messages__message_direction %}
Direction of message; outbound or inbound
{% enddocs %}

{% docs int_front_deel_messages__next_replied_at %}
For incoming messages, the timestamp of the next outbound reply
{% enddocs %}

{% docs int_front_deel_messages__previous_incoming_message_at %}
For outgoing messages, the timestamp of the previous incoming message
{% enddocs %}

# int_front_deel__conversation_tag_history
{% docs int_front_deel_conversation_tag_history__source_teammate_id %}
Unique Identifier of the teammate who triggered the tag change
{% enddocs %}

{% docs int_front_deel_conversation_tag_history__source_rule_id %}
Unique Identifier of the rule that triggered the tag change
{% enddocs %}

{% docs int_front_deel_conversation_tag_history__tag_source_type %}
Reason for the tag change; rule, teammate or gmail.
{% enddocs %}

{% docs int_front_deel_conversation_tag_history__tag_event_type %}
The type of change to the tag; "tag" or "untag"
{% enddocs %}

{% docs int_front_deel_conversation_tag_history__tag_updated_at %}
Timestamp of the tag change
{% enddocs %}

{% docs int_front_deel_conversation_tag_history__tag_removed_at %}
For 'tag' events, timestamp of when this tag is removed
{% enddocs %}

{% docs int_front_deel_conversation_tag_history__unique_key %}
Unique Identifier for the historic records of the conversation tags; uses conversation_id, tag_id, tag_updated_at, tag_event_type
{% enddocs %}