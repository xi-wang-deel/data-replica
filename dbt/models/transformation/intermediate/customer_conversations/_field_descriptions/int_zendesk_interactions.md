# int_zendesk_interactions

{% docs int_zendesk_interactions__organization_id %}
Organization with whom the interaction took place
{% enddocs %}

{% docs int_zendesk_interactions__channel %}
Channel where the interaction took place, in this case Zendesk
{% enddocs %}

{% docs int_zendesk_interactions__conversation_key %}
Conversation key linking multiple interactions. In the case of Zendesk, this is the Ticket ID.
{% enddocs %}

{% docs int_zendesk_interactions__interaction %}
Transcript of interaction if available
{% enddocs %}

{% docs int_zendesk_interactions__interaction_key %}
Unique key of interaction
{% enddocs %}

{% docs int_zendesk_interactions__participants %}
List of all known participants, mostly identified via Email Address
{% enddocs %}

{% docs int_zendesk_interactions__subject %}
Subject of interaction (e.g. Email, Chat, or Ticket) if applicable
{% enddocs %}

{% docs int_zendesk_interactions__end_at %}
Time when interaction ended
{% enddocs %}

{% docs int_zendesk_interactions__start_at %}
Time when interaction started
{% enddocs %}

{% docs int_zendesk_interactions__url %}
URL of Zendesk ticket
{% enddocs %}

{% docs int_zendesk_interactions__csat_answer1 %}
Captures the first answer related to customer feedback on how the ticket was handled
{% enddocs %}

{% docs int_zendesk_interactions__csat_answer2 %}
Captures the second answer related to customer feedback on how the ticket was handled
{% enddocs %}

{% docs int_zendesk_interactions__csat_additional_feedback %}
Captures free-text customer feedback on how the ticket was handled
{% enddocs %}

{% docs int_zendesk_interactions__participants_array %}
Array of emails of interaction participants
{% enddocs %}

{% docs int_zendesk_interactions__sender_email %}
Email of sender of interaction
{% enddocs %}

{% docs int_zendesk_interactions__sender_profile_id %}
Deel Profile ID of sender of interaction
{% enddocs %}