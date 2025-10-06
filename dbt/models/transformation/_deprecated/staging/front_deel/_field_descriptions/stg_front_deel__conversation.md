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

{% docs stg_front_deel_conversation__conversation_subject_type %}
Conversation subject separated into predetermined types, as discussed with the team. Currently this includes; 'ready_for_assignment', 'welcome', 'automatic_legalpad_invite', 'case_initiation_production', 'automatic_followup', 'immigration_team_intro', 'pending_team_review', 'post_intake_review', 'automatic_legalpad_collaborator_invite', 'client_response'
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