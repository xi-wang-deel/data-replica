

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

{% docs int_front_deel_messages__first_message_in_onboarding_case_created_at %}
For messages that are part of an onboarding case, the timestamp of the first message in the case
{% enddocs %}

{% docs int_front_deel_messages__last_message_in_onboarding_case_created_at %}
For messages that are part of an onboarding case, the timestamp of the last message in the case
{% enddocs %}

{% docs int_front_deel_messages__is_first_message_in_onboarding_case %}
Boolean to indicate if the message is the start of a new onboarding case
{% enddocs %}

{% docs int_front_deel_messages__is_last_message_in_onboarding_case %}
Boolean to indicate if the message is the end of a onboarding case
{% enddocs %}

{% docs int_front_deel_messages__message_recipient_count %}
Count of recipients of the message
{% enddocs %}

{% docs int_front_deel_messages__onboarding_case_recipient_email %}
Email address of the person related to the onboarding case
{% enddocs %}

{% docs int_front_deel_messages__message_from_email %}
Email address that the message has been sent from
{% enddocs %}

{% docs int_front_deel_messages__onboarding_case_visa_type %}
Type of visa being handled by the onboarding case that this message is part of. This is currently one of; 'O-1A', 'O-1B', 'H-1B', 'L-1A', 'L-1B', 'EB-1A', 'EB-1C', 'EB-1', 'EB-2', 'E-3', 'B-1', 'I-485', 'I-539', 'EAD', 'TN', 'AOS', 'F1 STEM OPT', 'STEM OPT', 'Green Card'.
{% enddocs %}

{% docs int_front_deel_messages__first_message_in_onboarding_case_id %}
For messages related to an onboarding case, unique identifier of the first message in the case
{% enddocs %}

{% docs int_front_deel_messages__last_message_in_onboarding_case_id %}
For messages related to an onboarding case, unique identifier of the last message in the case
{% enddocs %}

{% docs int_front_deel_messages__onboarding_case_id %}
For messages related to an onboarding case, unique identifier of the onboarding case. Formed using 'first_message_in_onboarding_case_id' and 'last_message_in_onboarding_case_id'
{% enddocs %}

{% docs int_front_deel_messages__previous_message_direction %}
Direction of the previous message in the conversation; inbound or outbound
{% enddocs %}

{% docs int_front_deel_messages__next_message_direction %}
Direction of the next message in the conversation; inbound or outbound
{% enddocs %}

{% docs int_front_deel_messages__attachment_types %}
List of attachment types on the message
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