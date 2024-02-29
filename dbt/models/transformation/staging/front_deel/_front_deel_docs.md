
# stg_front_deel__attachment

{% docs stg_front_deel_attachment__message_id %}
Attachments Table Message Unique Identifier
{% enddocs %}

{% docs stg_front_deel_attachment__attachment_file_name %}
Attachment file display name in message 
{% enddocs %}

{% docs stg_front_deel_attachment__attachment_url %}
Attachment url
{% enddocs %}

{% docs stg_front_deel_attachment__attachment_type %}
Attachment type (i.e; image, GIF, doc, etc) 
{% enddocs %}

{% docs stg_front_deel_attachment__attachment_index_in_message %}
Attachment numerical order in message
{% enddocs %}

{% docs stg_front_deel_attachment__attachment_size %}
Attachment size in kilobytes
{% enddocs %}

{% docs stg_front_deel_attachment__is_attachment_in_line %}
True if the attachement is inserted in the message body (ie: an image in the body of an email).
{% enddocs %}

{% docs stg_front_deel_attachment__fivetran_synced %}
Fivetran Connector sync timestamp
{% enddocs %}


# stg_front_deel__channel

{% docs stg_front_deel_channel__channel_id %}
Channel Table channel Unique Identifier
{% enddocs %}

{% docs stg_front_deel_channel__channel_address %}
Channel Address is the inbox email address receiving the messages
{% enddocs %}

{% docs stg_front_deel_channel__channel_type %}
Channel Type is the source where the message are received(i.e:gmail)
{% enddocs %}

{% docs stg_front_deel_channel__channel_sender_email %}
Is the Sender Email where the messages are sent from in the channel
{% enddocs %}

{% docs stg_front_deel_channel__fivetran_synced %}
Fivetran Connector sync timestamp
{% enddocs %}

{% docs stg_front_deel_channel__fivetran_deleted %}
Fivetran Connector delete timestamp
{% enddocs %}

{% docs stg_front_deel_channel__channel_settings %}
Variant Column  with the channel settings
{% enddocs %}


# stg_front_deel__comment

{% docs stg_front_deel_comment__comment_id %}
Comment Table Unique Identifier
{% enddocs %}

{% docs stg_front_deel_comment__conversation_id %}
Conversation Table Unique Identifier
{% enddocs %}

{% docs stg_front_deel_comment__author_id %}
Author/User Unique Identifier
{% enddocs %}

{% docs stg_front_deel_comment__comment_body %}
Comment content
{% enddocs %}

{% docs stg_front_deel_comment__comment_posted_at %}
Comment posting timestamp
{% enddocs %}

{% docs stg_front_deel_comment__fivetran_synced %}
Fivetran Connector sync timestamp
{% enddocs %}


# stg_front_deel__comment_mention

{% docs stg_front_deel_comment_mention__comment_id %}
Comment Table Unique Identifier
{% enddocs %}

{% docs stg_front_deel_comment_mention__teammate_id %}
Teammate Table Unique Identifier
{% enddocs %}

{% docs stg_front_deel_comment_mention__fivetran_synced %}
Fivetran Connector sync timestamp
{% enddocs %}

# stg_front_deel__contact

{% docs stg_front_deel_contact__contact_id %}
Contact Table Unique Identifier
{% enddocs %}

{% docs stg_front_deel_contact__contact_name %}
Contact Display Name
{% enddocs %}

{% docs stg_front_deel_contact__contact_description %}
Contact Description
{% enddocs %}

{% docs stg_front_deel_contact__contact_avatar_url %}
Contact Avatar Url
{% enddocs %}

{% docs stg_front_deel_contact__is_contact_a_spammer %}
True if Contact is considered a spammer
{% enddocs %}

{% docs stg_front_deel_contact__fivetran_synced %}
Fivetran Connector sync timestamp
{% enddocs %}

{% docs stg_front_deel_contact__fivetran_deleted %}
Fivetran Connector delete timestamp
{% enddocs %}


# stg_front_deel__contact


{% docs stg_front_deel_contact_handle__contact_account %}
Email used to handle the contact
{% enddocs %}

{% docs stg_front_deel_contact_handle__contact_account_source %}
Channel used to handle the contact. Can be email, phone, twitter, facebook, intercom, front_chat, or custom.
{% enddocs %}

{% docs stg_front_deel_contact_handle__contact_account_index %}
Numerical Order of the Email used to handle the contact
{% enddocs %}

{% docs stg_front_deel_contact_handle__fivetran_synced %}
Fivetran Connector sync timestamp
{% enddocs %}

{% docs stg_front_deel_contact_handle__fivetran_deleted %}
Fivetran Connector delete timestamp
{% enddocs %}

# stg_front_deel__conversation

{% docs stg_front_deel_conversation__conversation_id %}
Conversation Table Unique Identifier
{% enddocs %}

{% docs stg_front_deel_conversation__teammate_id %}
Teammate Table Unique Identifier
{% enddocs %}

{% docs stg_front_deel_conversation__last_message_id %}
Unique Identifier for the last Message in conversation 
{% enddocs %}

{% docs stg_front_deel_conversation__conversation_recipient %}
Account that received the conversation. Usually is the sender of the last incoming message.
{% enddocs %}

{% docs stg_front_deel_conversation__conversation_status %}
The status of the conversation; assigned, unassigned, archived or deleted
{% enddocs %}

{% docs stg_front_deel_conversation__conversation_subject %}
THe subject line of the first message of the conversation
{% enddocs %}

{% docs stg_front_deel_conversation__conversation_recipient_role %}
Recipient Role: to or from
{% enddocs %}

{% docs stg_front_deel_conversation__conversation_created_at %}
Conversation Creation timestamp
{% enddocs %}

{% docs stg_front_deel_conversation__fivetran_synced %}
Fivetran Connector sync timestamp
{% enddocs %}

{% docs stg_front_deel_conversation__fivetran_deleted %}
Fivetran Connector delete timestamp
{% enddocs %}



# stg_front_deel__conversation_inbox

{% docs stg_front_deel_conversation_inbox__inbox_id %}
Inbox Unique Identifier
{% enddocs %}

{% docs stg_front_deel_conversation_inbox__fivetran_synced %}
Fivetran Connector sync timestamp
{% enddocs %}


# stg_front_deel__conversation_status_history


{% docs stg_front_deel_conversation_status_history__target_teammate_id %}
Target teammate Unique Identifier
{% enddocs %}

{% docs stg_front_deel_conversation_status_history__source_teammate_id %}
Source teammate Unique Identifier
{% enddocs %}

{% docs stg_front_deel_conversation_status_history__source_rule_id %}
Source Rule Unique Identifier
{% enddocs %}

{% docs stg_front_deel_conversation_status_history__conversation_status %}
Conversation status (i.e deleted, archived, etc)
{% enddocs %}

{% docs stg_front_deel_conversation_status_history__conversation_source_type %}
Conversation status (i.e deleted, archived, etc)
{% enddocs %}

{% docs stg_front_deel_conversation_status_history__conversation_updated_at %}
Conversation Updated timestamp
{% enddocs %}

{% docs stg_front_deel_conversation_status_history__fivetran_synced %}
Fivetran Connector sync timestamp
{% enddocs %}



# stg_front_deel__conversation_tag

{% docs stg_front_deel_conversation_tag__tag_id %}
Tag Table Unique Identifier
{% enddocs %}



# stg_front_deel__conversation_tag_history

{% docs stg_front_deel_conversation_tag_history__tag_source_type %}
Channel Source type for the tag (i.e: gmail)
{% enddocs %}

{% docs stg_front_deel_conversation_tag_history__tag_event_type %}
Event type for the tag (i.e: tag)
{% enddocs %}

{% docs stg_front_deel_conversation_tag_history__tag_updated_at %}
Tag Updated timestamp
{% enddocs %}



# stg_front_deel__follower

# stg_front_deel__inbox

{% docs stg_front_deel_inbox__inbox_id %}
Inbox Table Unique Identifier
{% enddocs %}

{% docs stg_front_deel_inbox__inbox_address %}
Inbox account address
{% enddocs %}

{% docs stg_front_deel_inbox__inbox_type %}
Inbox type depending on the channel (i.e:gmail)
{% enddocs %}

{% docs stg_front_deel_inbox__inbox_name %}
Inbox display name
{% enddocs %}

{% docs stg_front_deel_inbox__inbox_sender_account %}
Inbox sender account
{% enddocs %}

{% docs stg_front_deel_inbox__fivetran_synced %}
Fivetran Connector sync timestamp
{% enddocs %}

{% docs stg_front_deel_inbox__fivetran_deleted %}
Fivetran Connector delete timestamp
{% enddocs %}

{% docs stg_front_deel_inbox__is_deeler_personal_inbox %}
Boolean to indicate if the inbox is the personal inbox of a Deel team member. This is identified by matching the inbox sender address with '%.%@deel.com'
{% enddocs %}

{% docs stg_front_deel_inbox__is_legalpad_personal_inbox %}
Boolean to indicate if the inbox is the personal inbox of a Legalpad team member. This is identified by matching the inbox sender address with '%.%@legalpad.io'
{% enddocs %}



# stg_front_deel__inbox_channel


# stg_front_deel__message

{% docs stg_front_deel_message__message_id %}
Message Table Unique Identifier
{% enddocs %}

{% docs stg_front_deel_message__conversation_id %}
Conversation Table Unique Identifier
{% enddocs %}

{% docs stg_front_deel_message__author_id %}
Author/User Table Unique Identifier
{% enddocs %}

{% docs stg_front_deel_message__message_type %}
Message channel type i.e: email
{% enddocs %}

{% docs stg_front_deel_message__message_blurb %}
Message short summary
{% enddocs %}

{% docs stg_front_deel_message__message_body %}
Message text body
{% enddocs %}

{% docs stg_front_deel_message__is_message_inbound %}
Is True if Message is internal/inbound
{% enddocs %}

{% docs stg_front_deel_message__message_created_at %}
Message creation timestamp
{% enddocs %}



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



# stg_front_deel__rule

{% docs stg_front_deel_rule__rule_id %}
Rule Table Unique Identifier
{% enddocs %}

{% docs stg_front_deel_rule__rule_name %}
Name give to each rule
{% enddocs %}



# stg_front_deel__rule_action

{% docs stg_front_deel_rule_action__rule_action %}
Action or automation linked to each Rule
{% enddocs %}


{% docs stg_front_deel_rule_action__rule_index %}
Action numerical order in rule
{% enddocs %}



# stg_front_deel__tag

{% docs stg_front_deel_tag__tag_id %}
Tag Table Unique Identifier
{% enddocs %}


{% docs stg_front_deel_tag__tag_name %}
Tag Display Name
{% enddocs %}



# stg_front_deel__team

{% docs stg_front_deel_team__team_id %}
Team Table Unique Identifier
{% enddocs %}


{% docs stg_front_deel_team__team_name %}
Team Display Name
{% enddocs %}

# stg_front_deel__teammate

{% docs stg_front_deel_teammate__teammate_id %}
Teammate/User Table Unique Identifier
{% enddocs %}


{% docs stg_front_deel_teammate__teammate_email %}
User email
{% enddocs %}

{% docs stg_front_deel_teammate__teammate_username %}
User display name
{% enddocs %}

{% docs stg_front_deel_teammate__teammate_first_name %}
User first name
{% enddocs %}

{% docs stg_front_deel_teammate__teammate_last_name %}
User last name
{% enddocs %}

{% docs stg_front_deel_teammate__is_teammate_admin %}
True if User is admin
{% enddocs %}

{% docs stg_front_deel_teammate__is_teammate_available %}
True if User is available
{% enddocs %}


# stg_front_deel__team_inbox

# stg_front_deel__team_teammate
