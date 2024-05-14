 # zendesk_support_deel__satisfaction_rating

{% docs zendesk_support_deel__satisfaction_rating__ticket_id %}
Primary key. Automatically assigned when the ticket is created.
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__csat_source %}
Indicates the source that captured the CSAT: Zendesk, Simplesat, Cohere or Zowie.
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__is_negative_csat %}
Field in the Zendesk Ticket that indicates if the csat is still negative or was reverted afterwards
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__l1_csat_agent %}
Agent that recevied the L1 csat score
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__l1_csat_agent_age %}
Months the agent has been already working in the company
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__l1_csat_agent_cohort %}
Timestamp indicating the cohort the agent belongs to - usually the day the started working in the company
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__l1_csat_agent_cohort_flag %}
Boolean to have the possibility to filter out the casts the new agents received in their training period - Usually is 3 weeks after their starting date
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__l1_csat_agent_cohort_starting_flag %}
Timestamp indicating the moment the agent finished the training period and their tickets csats will be considered to track their performance
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__l1_csat_agent_csat_followup %}
Customer freetext feedback
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__l1_csat_agent_pod %}
Pod the agent belongs to
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__l1_csat_agent_resolution %}
Customer field for feedback towards the agents resolution
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__l1_csat_agent_team_lead %}
Team the agent belongs to
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__l1_csat_other_feedback %}
Customer other freetext feedback they can submit
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__l1_csat_reason %}
Customer field for feedback towards the reason for the score submitted
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__l1_csat_score %}
L1 csat score ( 1 to 5)
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__l2_csat_agent_email %}
The email of the Level 2 CSAT agent.
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__l2_csat_agent_name %}
The name of the Level 2 CSAT agent.
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__l2_csat_follow_up_answer %}
Customers' follow-up answer given by the L2 score.
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__l2_csat_score %}
Customers' L2 CSAT score.
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__created_at %}
Creation Timestamp
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__l1_csat_inserted_at %}
L1 Csat Insertion Timestamp
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__l2_csat_inserted_at %}
L2 Csat Insertion Timestamp
{% enddocs %}

# zendesk_support_deel__events_history
{% docs zendesk_support_deel_events_history__event_subcategory %}
A more detailed breakdown of the event category which highlights the "initial" event, the "last" event, and other general updates.
{% enddocs %}
