# outbound_customer_conversation_interactions

{% docs outbound_customer_conversation_interactions__initiator %}
Initiator of the interaction
{% enddocs %}

{% docs outbound_customer_conversation_interactions__initiator_category %}
Profile category of initiator
{% enddocs %}

{% docs outbound_customer_conversation_interactions__audience_category %}
Transformed profile category of audience
{% enddocs %}

{% docs outbound_customer_conversation_interactions__deel_participants %}
All emails and Profile ID's of conversation participants from Deel
{% enddocs %}

{% docs outbound_customer_conversation_interactions__total_deel_participants %}
Number of conversation participants from Deel
{% enddocs %}

{% docs outbound_customer_conversation_interactions__external_participants %}
All emails and Profile ID's of conversation participants not from Deel
{% enddocs %}

{% docs outbound_customer_conversation_interactions__total_external_participants %}
Number of conversation participants not from Deel
{% enddocs %}

{% docs outbound_customer_conversation_interactions__aisat_score_normalized %}
Normalized version of AISAT score ranging from 0 to 1
{% enddocs %}

{% docs outbound_customer_conversation_interactions__sentiment_category %}
Negative if aisat_score_normalized is < 0.5, otherwise positive
{% enddocs %}