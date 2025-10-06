# int_support_case_components

{% docs int_support_case_components__unique_key %}
Unique key of this model. Formed from root_ticket_id and start_at
{% enddocs %}

{% docs int_support_case_components__agent_user_id %}
Name of the agent that is assigned to the support case in this time slice
{% enddocs %}

{% docs int_support_case_components__component_combination_key %}
Unique key of the combination of team, agent, and event on the support case
{% enddocs %}

{% docs int_support_case_components__duration_seconds %}
Length of time that the time slice lasts
{% enddocs %}

{% docs int_support_case_components__escalation_group %} 
Group of escalation that the support case is in in this time slice
{% enddocs %}

{% docs int_support_case_components__escalation_level %}
Level of escalation that the support case is in in this time slice
{% enddocs %}

{% docs int_support_case_components__active_ticket_id %}
ID of the ticket that was active at the time of this event
{% enddocs %}

{% docs int_support_case_components__escalation_chain_depth %}
Distance from the root ticket that this event is on
{% enddocs %}

{% docs int_support_case_components__event %}
Event that is happening on the support case in this time slice
This includes;
ai_chat, agent_chat, time_to_assign, (status of the ticket), agent_active
{% enddocs %}

{% docs int_support_case_components__group_id %}
ID of the Zendesk group that is assigned to the support case in this time slice
{% enddocs %}
