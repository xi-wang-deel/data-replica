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
