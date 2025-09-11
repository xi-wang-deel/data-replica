# int_zendesk_support_deel__tickets_base_conversation

## IDs

{% docs int_zendesk_support_deel__tickets_base_conversation__unique_key %}
Primary key of model
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_base_conversation__message_id %}
Unique identifier for Message (VARCHAR)
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_base_conversation__chat_id %}
Unique identifier for Chat (VARCHAR)
{% enddocs %}

## Strings

{% docs int_zendesk_support_deel__tickets_base_conversation__role %}
The role of the user sending the message
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_base_conversation__user_email %}
Email address for User (VARCHAR)
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_base_conversation__type %}
The type of message/comment; 'comment' or 'chat'
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_base_conversation__body %}
Body of the message/comment
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_base_conversation__user_name %}
Name of User (VARCHAR)
{% enddocs %}

# Numerics


{% docs int_zendesk_support_deel__tickets_base_conversation__number_of_attachments %}
Total number of attachments sent in the message.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_base_conversation__consecutive_comments_by_user_after_2hs %}
Rolling count of the number of consecutive comments left by the same user_id after 2 hours. 
This can be used to identify followup messages sent by the agent or the requester due to lack of response.
{% enddocs %}

## Booleans

{% docs int_zendesk_support_deel__tickets_base_conversation__is_employee_experience %}
Indicates if the person sending the message is an HRX employee (in HR Experience group)
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_base_conversation__is_customer_support %}
Indicates if the person sending the message is a CX employee (in L1 Support or L2 Support group)
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_base_conversation__is_payroll %}
Indicates if the person sending the message is a Payroll employee (in Payroll group)
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_base_conversation__is_public %}
Indicates if the comment is public
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_base_conversation__is_user_followup_after_2hs %}
Boolean to indicate if this message is a followup by the same user, more than 2 hours since their previous message with no reply in between.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_base_conversation__is_consecutive_user_role %}
Boolean to indicate if the comment is a consecutive comment on a ticket by a user.
eg an end user comment following a previous enduser comment
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_base_conversation__is_consecutive_public_user_role %}
Boolean to indicate if the comment is a consecutive PUBLIC comment on a ticket by a user.
eg an end user public comment following a previous enduser public comment.
Does not take internal comments into account
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_base_conversation__is_last_comment_on_ticket %}
Boolean to indicate if this message is the last one on the ticket
{% enddocs %}

## Timestamps

{% docs int_zendesk_support_deel__tickets_base_conversation__created %}
Timestamp when the comment was left
{% enddocs %}

