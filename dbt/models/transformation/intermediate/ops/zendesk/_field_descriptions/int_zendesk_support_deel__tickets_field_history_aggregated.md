# int_zendesk_support_deel__tickets_field_history_aggregated

## IDs

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__first_group_id_ever %}
Unique ID of the first group on the ticket
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__feedback_agent_id %}
Unique identifier of the agent giving feedback (from agent filling custom fields)
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__agent_assigned_atm_incident_raised_user_id %}
Unique Identifier of the user assigned to the ticket at the time the incident was raised (when field_name = 'Incident Type')
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__csat_owner_agent_id %}
Unique identifier for Csat Owner Agent (VARCHAR)
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__top_agent_by_assigned_time_id %}
The ID of the support agent who was **assigned to the ticket for the longest cumulative duration**.  
This field helps identify which agent spent the most time assigned to a ticket throughout its lifecycle.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__top_agent_by_open_time_id %}
The ID of the support agent who had the ticket **open under their name for the longest duration**.  
This field helps track which agent was primarily responsible for the ticket open time, regardless of assignment changes.
{% enddocs %}

## Strings

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__first_solver_name %}
Name of the first solver on the ticket
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__first_ever_form_name %}
First form attached to the ticket
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__first_group_ever %}
Unique ID of the first group on the ticket
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__second_group_ever %}
Second group on the ticket
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__last_group_ever %}
Most recent group on the ticket
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__last_group_category_ever %}
Most recent group category on the ticket
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__first_group_category_ever %}
First group category on the ticket
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__first_group_subcategory_ever %}
First group subcategory on the ticket
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__deel_advance_decision %}
Decision regarding Deel advance
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__poa_decision %}
Decision regarding POA
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__eor_quote_decision %}
Decision regarding EOR quote
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__product_area %}
Product area related to the ticket
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__request_type %}
Type of request on the ticket
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__csat_group_assigned_category %}
Description for Csat Group Assigned Category (VARCHAR)
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__csat_agent_csat_followup %}
Description for Csat Agent Csat Followup (VARCHAR)
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__csat_reason %}
Description for Csat Reason (VARCHAR)
{% enddocs %}

## Booleans

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__is_negative_csat %}
Description for Is Negative Csat (VARCHAR)
{% enddocs %}

## Numerics

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__number_of_assignee_changes %}
Number of times the assignee of the ticket has changed
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__number_of_distinct_assignees %}
Number of unique assignees on the ticket
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__number_of_cx_distinct_assignees %}
Number of unique assignees that are in L1 Support group category
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__number_of_distinct_groups %}
Number of unique groups assigned to the ticket
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__number_of_cx_distinct_groups %}
Number of unique groups on the ticket that are in L1 Support group category
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__duration_ft_pending_fintech_support %}
The total duration (in seconds) a Zendesk ticket remained in the **"Pending Fintech Support"** status.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__duration_ft_pending_internal_escalations %}
The cumulative time (in seconds) a ticket spent in the **"Pending Internal Escalations"** state.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__duration_ft_pending_psp %}
The amount of time (in seconds) a ticket was marked as **"Pending PSP"** (Payment Service Provider).
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__falcon_reported %}
Falcon reported flag
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__csat_score %}
Description for Csat Score (VARCHAR)
{% enddocs %}

## Timestamps

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__csat_created_at %}
Timestamp when CSAT was created
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__first_updated_status_at %}
Timestamp when the ticket status was first changed
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__last_updated_status_at %}
Timestamp when the status field was last updated
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__last_updated_by_assignee_at %}
Timestamp when the assignee field was last updated
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__last_updated_by_requester_at %}
Timestamp when the requester field was last updated
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__solved_at %}
Timestamp when the ticket was last solved
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__first_solved_or_closed_at %}
Timestamp when the ticket was first moved to 'closed' or 'solved'
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__closed_at %}
Timestamp when the ticket was last moved to 'closed'
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__first_closed_at %}
Timestamp when the ticket was first moved to 'closed'
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__first_open_at %}
Timestamp when the ticket was first moved to 'open'
{% enddocs %}

{% docs int_zendesk_support_deel__tickets_field_history_aggregated__first_assigned_at %}
Timestamp when the ticket was first assigned to an agent
{% enddocs %}

