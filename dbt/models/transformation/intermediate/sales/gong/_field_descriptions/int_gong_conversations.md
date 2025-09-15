# int_gong_conversations

{% docs int_gong_conversations__conversation_id %}
The Gong ID of the conversation
{% enddocs %}

{% docs int_gong_conversations__meeting_key%}
Gong IDs of the meeting
{% enddocs %}

{% docs int_gong_conversations__conversation_start_date %}
The start date of the conversation as provided by Gong
{% enddocs %}

{% docs int_gong_conversations__is_meeting %}
Indicates whether the conversation is a scheduled meeting (A meeting may or may not have an associated call recording)
{% enddocs %}

{% docs int_gong_conversations__is_call %}
Indicates whether the conversation is a call (A call may or may not have been scheduled as a meeting)
{% enddocs %}

{% docs int_gong_conversations__owner_salesforce_user_id %}
Salesforce user ID of the conversation owner
{% enddocs %}

{% docs int_gong_conversations__salesforce_account_id_list %}
List of the Salesforce account IDs associated with the conversation (based on contexts data)
{% enddocs %}

{% docs int_gong_conversations__organization_id_list %}
List of the organizations IDs associated with the conversation (based on the join using account id or account name)
{% enddocs %}

{% docs int_gong_conversations__salesforce_account_name_list %}
List of the Salesforce account names associated with the conversation (based on contexts data)
{% enddocs %}

{% docs int_gong_conversations__call_duration_minutes %}
The difference, in minutes, between start_datetime and end_datetime
{% enddocs %}

{% docs int_gong_conversations__participant_email_list %}
List of all participants emails
{% enddocs %}

{% docs int_gong_conversations__external_participants_enriched %}
Field containing details of all external participants in the call or meeting, including their email, POC level, and management level. The management level is a normalized field derived from the participant’s job title.
{% enddocs %}

{% docs int_gong_conversations__internal_participants %}
Field containing the emails of the internal participants in the call or meeting, found through email containing 'deel'.
{% enddocs %}

{% docs int_gong_conversations__salesforce_user_id_list %}
List of the participants Salesforce user IDs 
{% enddocs %}

{% docs int_gong_conversations__number_of_attendees %}
The total number of attendees on the call (Calculated by counting the distinct pariticipant names for each call)
{% enddocs %}

{% docs int_gong_conversations__number_of_deel_attendees %}
The total number of attendees on the call (Calculated by counting the distinct pariticipant emails which contain deel.com)
{% enddocs %}

{% docs int_gong_conversations__only_deel_attendees %}
True if the number_of_attendees equals number_of_deel_attendees, meaning that all participants are Deelers
{% enddocs %}

{% docs int_gong_conversations__has_scorecard %}
True if the conversation has a scorecard filled out
{% enddocs %}

{% docs int_gong_conversations__avg_scorecard_score %}
Average score received from all scorecards on a conversation
{% enddocs %}