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

{% docs zendesk_support_deel__satisfaction_rating__csat_agent %}
Agent that recevied the L1 csat score
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__csat_agent_age %}
Months the agent has been already working in the company
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__csat_agent_cohort %}
Timestamp indicating the cohort the agent belongs to - usually the day the started working in the company
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__csat_agent_cohort_flag %}
Boolean to have the possibility to filter out the casts the new agents received in their training period - Usually is 3 weeks after their starting date
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__csat_agent_cohort_starting_flag %}
Timestamp indicating the moment the agent finished the training period and their tickets csats will be considered to track their performance
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__csat_agent_csat_followup %}
Customer freetext feedback
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__csat_agent_pod %}
Pod the agent belongs to
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__csat_agent_resolution %}
Customer field for feedback towards the agents resolution
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__csat_agent_team_lead %}
Team the agent belongs to
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__csat_other_feedback %}
Customer other freetext feedback they can submit
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__csat_reason %}
Customer field for feedback towards the reason for the score submitted
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__csat_score %}
L1 csat score ( 1 to 5)
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__created_at %}
Creation Timestamp
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__csat_inserted_at %}
Csat Insertion Timestamp
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__dsat_remediation_ticket_id %}
Unique ID of the latest linked ticket created to remediate the DSAT
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__dsat_remediation_created_at %}
Timestamp of when the latest linked ticket to remediate the DSAT was created
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__intryc_list_qa_flywheel_question_comments %}
List of QA Data Capture and Flywheel (question groups) question comments formated and groupped togather.
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__intryc__list_of_all_question_comments %}
List of all question comments formated and groupped togather, regarless of the question group.
{% enddocs %}