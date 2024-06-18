# stg_front_deel__events_export

{% docs stg_front_deel_events_export__event_inbox_unique_id %}
Unique ID of the model created from event_id and inbox_id
{% enddocs %}

{% docs stg_front_deel_events_export__event_id %}
Event Unique Identifier
{% enddocs %}

{% docs stg_front_deel_events_export__tag_ids %}
List of tag IDs on the linked conversation after the event has happened
{% enddocs %}

{% docs stg_front_deel_events_export__tag_ids_at_event_time %}
List of tag IDs on the linked conversation before the event has happened
{% enddocs %}

{% docs stg_front_deel_events_export__previous_inbox_ids %}
List of inbox IDs that the conversation has previous been in
{% enddocs %}

{% docs stg_front_deel_events_export__inbox_ids_at_event_time %}
List of inbox IDs on the linked conversation at the time of the event
{% enddocs %}

{% docs stg_front_deel_events_export__portal_message_id %}
Unique Message Identifier that is displayed in the Front portal
{% enddocs %}

{% docs stg_front_deel_events_export__portal_event_id %}
Unique Event Identifier that is displayed in the Front portal
{% enddocs %}

{% docs stg_front_deel_events_export__portal_conversation_id %}
Unique Conversation Identifier that is displayed in the Front portal
{% enddocs %}

{% docs stg_front_deel_events_export__event_type %}
Type of event that has happened. One of: out_reply, inbound, unassign, outbound, comment, reopen, mention, restore, untag, assign, snooze, move, reminder, trash, archive, tag
{% enddocs %}

{% docs stg_front_deel_events_export__event_source %}
Source of event. One of: teammate, vacation_responder, unavailable, sending, gmail, front, smtp, reminder, rule, public_api
{% enddocs %}

{% docs stg_front_deel_events_export__message_direction %}
Direction of the message: inbound or outbound
{% enddocs %}

{% docs stg_front_deel_events_export__conversation_status %}
Status of the conversation before the event
{% enddocs %}

{% docs stg_front_deel_events_export__conversation_status_at_event_time %}
Status of the conversation after/at the time of the event
{% enddocs %}

{% docs stg_front_deel_events_export__inbox_names_at_event_time %}
List of inboxes on the linked conversation after/at the time of the event
{% enddocs %}

{% docs stg_front_deel_events_export__attributed_to_username %}
Username of the teammate that did the event
{% enddocs %}

{% docs stg_front_deel_events_export__assignee_username %}
Username of the teammate that the message is assigned to
{% enddocs %}

{% docs stg_front_deel_events_export__author_username %}
Username of the teammate that sent the message
{% enddocs %}

{% docs stg_front_deel_events_export__contact_names %}
List of names of the contacts on the message (including author, receiver, cc, bcc)
{% enddocs %}

{% docs stg_front_deel_events_export__contact_emails %}
List of emails of the contacts on the message (including author, receiver, cc, bcc)
{% enddocs %}

{% docs stg_front_deel_events_export__account_names %}
List of account names on the message
{% enddocs %}

{% docs stg_front_deel_events_export__message_recipient_emails %}
List of email addresses receiving the message
{% enddocs %}

{% docs stg_front_deel_events_export__message_cc_emails %}
List of email addresses cc'd on the message
{% enddocs %}

{% docs stg_front_deel_events_export__message_bcc_emails %}
List of email addresses bcc'd on the message
{% enddocs %}

{% docs stg_front_deel_events_export__conversation_tag_names %}
List of tag names before the event
{% enddocs %}

{% docs stg_front_deel_events_export__conversation_tag_names_at_event_time %}
List of tag names before the event
{% enddocs %}

{% docs stg_front_deel_events_export__conversation_segment %}
Segment index within the conversation. This is dictated by "inactivity rules" defined within Front.
{% enddocs %}

{% docs stg_front_deel_events_export__reaction_time_secs %}
For outbound messages, the number of seconds between the previous inbound message and some event happening on the conversation (reply, assigned etc)
{% enddocs %}

{% docs stg_front_deel_events_export__total_reply_time_secs %}
{waiting on Front confirmation}
{% enddocs %}

{% docs stg_front_deel_events_export__handle_time_secs %}
For outbound messages, the number of seconds between starting a draft message and sending the message
{% enddocs %}

{% docs stg_front_deel_events_export__response_time_secs %}
For outbound messages, the number of seconds between the previous inbound message, and this message being sent in reply (includes reaction and handle time)
{% enddocs %}

{% docs stg_front_deel_events_export__stage_resolution_time_secs %}
{waiting on Front confirmation}
{% enddocs %}

{% docs stg_front_deel_events_export__replies_to_resolution_secs %}
{waiting on Front confirmation}
{% enddocs %}

{% docs stg_front_deel_events_export__tag_application_duration_secs %}
For untag event types, the numbers of secs that the tag was active
{% enddocs %}

{% docs stg_front_deel_events_export__is_autoreply %}
True if the outbound reply is automated by Front, False if it is a manual reply
{% enddocs %}

{% docs stg_front_deel_events_export__is_new_conversation %}
{waiting on Front confirmation}
{% enddocs %}

{% docs stg_front_deel_events_export__is_first_response %}
True if the message is the first outbound message in the conversation, False if not
{% enddocs %}

{% docs stg_front_deel_events_export__is_in_business_hours %}
True if the event happens within the business hours defined in the Front portal, False if it is outside business hours
{% enddocs %}

{% docs stg_front_deel_events_export__is_segment_closed %}
True if the event happened within a segment that is now closed, False if segment is still open
{% enddocs %}

{% docs stg_front_deel_events_export__segment_contains_messages %}
True if the conversation segment contains messages, False if the segment only contains activities
{% enddocs %}

{% docs stg_front_deel_events_export__event_created_at %}
Timestamp of the event
{% enddocs %}

{% docs stg_front_deel_events_export__segment_start_at %}
Timestamp of the start of the conversation segment
{% enddocs %}

{% docs stg_front_deel_events_export__segment_end_at %}
Timestamp of the end of the conversation segment
{% enddocs %}

{% docs stg_front_deel_events_export__last_segment_event_at %}
Timestamp of the last event that happened in the segment
{% enddocs %}

{% docs stg_front_deel_events_export__snowflake_ingestion_timestamp %}
Timestamp of when the event was ingested into Snowflake
{% enddocs %}

{% docs stg_front_deel_events_export__conversation_segment_id %}
Unique Identifier of the conversation segment created from conversation_id and conversation_segment
{% enddocs %}