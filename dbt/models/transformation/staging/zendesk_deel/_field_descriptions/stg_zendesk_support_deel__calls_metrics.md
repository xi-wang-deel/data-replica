# stg_zendesk_support_deel__calls_metrics

## IDs

{% docs stg_zendesk_support_deel__calls_metrics__call_metric_id %}
Primary Key Automatically assigned when the call is created
{% enddocs %}

{% docs stg_zendesk_support_deel__calls_metrics__ticket_id %}
Unique identifier for Ticket (VARCHAR)
{% enddocs %}

{% docs stg_zendesk_support_deel__calls_metrics__agent_id %}
Unique identifier for Agent (VARCHAR)
{% enddocs %}

## Strings

{% docs stg_zendesk_support_deel__calls_metrics__direction %}
Inbound or outbound. The agent or customer who initialized the call
{% enddocs %}

{% docs stg_zendesk_support_deel__calls_metrics__completion_status %}
Status of the call. Allowed values are "completed", "abandoned_in_queue", "abandoned_in_ivr", "abandoned_in_voicemail", "abandoned_on_hold", "pending_voicemail", or "failed"
{% enddocs %}

{% docs stg_zendesk_support_deel__calls_metrics__call_recording_consent %}
Call recording consent value configured for the phone number. Allowed values are "always", "opt_in", "opt_out" or "never"
{% enddocs %}

{% docs stg_zendesk_support_deel__calls_metrics__duration %}
Call duration in seconds
{% enddocs %}

## Numerics

{% docs stg_zendesk_support_deel__calls_metrics__wait_time %}
How long in seconds the customer was in the call before an agent answered
{% enddocs %}

{% docs stg_zendesk_support_deel__calls_metrics__hold_time %}
Sum of how long in seconds the customer was placed on hold by an agent(s)
{% enddocs %}

{% docs stg_zendesk_support_deel__calls_metrics__talk_time %}
Sum of how long in seconds the customer was in conference with an agent(s). If a call is not accepted by an agent this will be 0
{% enddocs %}

{% docs stg_zendesk_support_deel__calls_metrics__time_to_answer %}
How long in seconds the customer waited for an agent to answer after hearing the Available agents greeting
{% enddocs %}

{% docs stg_zendesk_support_deel__calls_metrics__wrap_up_time %}
Sum of how long in seconds the agent(s) spent in wrap up
{% enddocs %}

{% docs stg_zendesk_support_deel__calls_metrics__consultation_time %}
Sum of how long in seconds agents consulted with each other while the customer was on hold
{% enddocs %}

{% docs stg_zendesk_support_deel__calls_metrics__phone_number %}
Talk phone associated with the call. If this a digital line, the digital line nickname.
{% enddocs %}

## Timestamps

{% docs stg_zendesk_support_deel__calls_metrics__created_at %}
When the call was created
{% enddocs %}

{% docs stg_zendesk_support_deel__calls_metrics__updated_at %}
When the call object was last updated
{% enddocs %}

