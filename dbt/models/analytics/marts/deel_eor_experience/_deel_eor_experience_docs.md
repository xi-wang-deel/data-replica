### EOR Onboarding Escalations

{% docs deel_eor_experience__onboarding_escalations__escalation_event_id %}
Unique id for each row. Originates from profile_note_id in profile_notes table.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__onboarding_flow_id %}
ID indicating the onboarding flow in which the escalation happened. Can be joined to onboarding_flows tables.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__onboarding_status_id %}
ID indicating the exact onboarding status in which the escalation happened
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__profile_id %}
ID for the employee profile.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__escalation_reporter_id %}
Person who left the escalation note - can be joined to dim_user table and is compatible with other contract types.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__leading_event_id %}
ID indicating the event wherein the onboarding flow entered the onboarding_status_id.
Can be joined to fact_eor_employee_onboarding_logs.unique_key.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__resolution_event_id %}
ID indicating the event wherein the onboarding flow exited the status in which the escalation happened.
Can be joined to fact_eor_employee_onboarding_logs.unique_key.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__resolution_next_status_id %}
ID indicating the status that the onboarding flow entered after the escalation was resolved.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__return_event_id %}
ID indicating the event in which the escalation was returned from HRX to GSC. Originates from profile_note_id in profile_notes table.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__return_reporter_id %}
Person who left the de-escalation note - can be joined to dim_user table and is compatible with other contract types.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__onboarding_status_name %}
Name of the onboarding status in which the escalation happened.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__user_email %}
Employee email address
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__employment_country %}
Employment country
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__escalation_status %}
Status of the escalation. 

VALUES: 

- returned & resolved: De-escalated back from HRX to GSC, and the onboarding flow proceeded past the status it was escalated in.
- returned: De-escalated back from HRX to GSC. The onboarding flow never proceeded past the status it was escalated in.
- resolved: The onboarding flow never proceeded past the status it was escalated in.
- escalated: Still pending; No return nor resolution yet.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__escalation_reporter_email %}
Email address of the person who left the escalation note.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__escalation_reason %}
Text of the note explaining the reason for escalation
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__leading_event_name %}
Human-readable description of the event wherein the onboarding flow entered the status in which it was escalated.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__resolution_event_name %}
Human-readable description of the event wherein the onboarding flow exited the status in which it was escalated.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__return_reporter_email %}
Email address of the person who left the de-escalation note.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__return_reason %}
Email address of the person who left the de-escalation note.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__escalation_timestamp %}
Timestamp when the escalation was raised. Refers to creation date, not modification date.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__leading_event_timestamp %}
Timestamp of the event wherein the onboarding flow entered the status in which it was escalated.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__resolution_timestamp %}
Timestamp of the event wherein the onboarding flow exited the status in which it was escalated.
{% enddocs %}

{% docs deel_eor_experience__onboarding_escalations__return_timestamp %}
Timestamp of the event wherein the escalation was returned from HRX to GSC.
{% enddocs %}

## EOR Termination Flows

{% docs eor_termination_flows__deposit_refund_step__sent_at %}
Time when we send the deposit refund back to the client
{% enddocs %}