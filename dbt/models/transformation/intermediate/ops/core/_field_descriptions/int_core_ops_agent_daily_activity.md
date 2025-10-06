# int_core_ops_agent_daily_activity

{% docs int_core_ops_agent_daily_activity__unique_key %}
Unique key of the model, one row per user per day. Uses deel_user_id, jira_user_id, zendesk_user_id, date.
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__deel_user_id %}
Unique ID of the deel user of the agent
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__jira_user_id %}
Unique Jira user ID of the agent
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zendesk_user_id %}
Unique Zendesk user ID of the agent
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__reporting_date %}
Date
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__deel_work_email %}
Deel email address of the agent
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__agent_department %}
Department of the agent
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__agent_team %}
Team of the agent, extracted from the department
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__jira_handlings %}
Number of times the agent handled Jira tickets during this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__jira_issues_assigned %}
Number of Jira issues the agent was assigned to on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__jira_issues_finally_resolved %}
Number of Jira issues resolved (and not reopened) on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__jira_issues_touched %}
Number of Jira issues touched by the agent on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__agent_job_title %}
Job title of the agent
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__agent_name %}
Name of the agent
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_avg_csat_score %}
Average CSAT score of Zendesk tickets for this agent on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_avg_qa_score %}
Average QA score for this agent on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_csat_total %}
Total of CSAT score for this agent on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_handlings %}
Number of times the agent handled Zendesk tickets during this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_qa_score_total %}
Total of QA scores for this agent on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_assigned %}
Number of Zendesk tickets the agent was assigned to on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_handled %}
Number of Zendesk tickets the agent handled on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_finally_solved %}
Number of Zendesk tickets the agent solved (and were not reopened) on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_touched %}
Number of Zendesk tickets touched by the agent on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_csat %}
Number of Zendesk tickets with CSAT scores on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_passed_qa %}
Number of Zendesk tickets with QA evaluations that passed on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_qa %}
Number of Zendesk tickets with QA evaluations on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_first_reply_time_breaches %}
Number of times the agent breached the FRT SLA on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_next_reply_time_breaches %}
Number of times the agent breached the NRT SLA on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_requester_wait_time_breaches %}
Number of times the agent breached the TPT SLA on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_resolution_time_breaches %}
Number of times the agent breached the TRT SLA on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_first_reply_time_fulfillments %}
Number of times the agent fulfilled the FRT SLA on this day, regardless of whether the SLA was met or not
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_next_reply_time_fulfillments %}
Number of times the agent fulfilled the NRT SLA on this day, regardless of whether the SLA was met or not
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_requester_wait_time_fulfillments %}
Number of times the agent fulfilled the TPT SLA on this day, regardless of whether the SLA was met or not
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_resolution_time_fulfillments %}
Number of times the agent fulfilled the TRT SLA on this day, regardless of whether the SLA was met or not
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_first_reply_time_breached_fulfillments %}
Number of times the agent fulfilled the FRT SLA outside the SLA on this day (and the same agent breached the SLA)
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_next_reply_time_breached_fulfillments %}
Number of times the agent fulfilled the NRT SLA outside the SLA on this day (and the same agent breached the SLA)
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_requester_wait_time_breached_fulfillments %}
Number of times the agent fulfilled the TPT SLA outside the SLA on this day (and the same agent breached the SLA)
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_resolution_time_breached_fulfillments %}
Number of times the agent fulfilled the TRT SLA outside the SLA on this day (and the same agent breached the SLA)
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_total_business_seconds_used_to_fulfill_frt %}
Total number of business seconds taken for all FRT SLAs fulfilled by this agent across all tickets on this day.
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_total_business_seconds_used_to_fulfill_nrt %}
Total number of business seconds taken for all NRT SLAs fulfilled by this agent across all tickets on this day.
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_total_business_seconds_used_to_fulfill_tpt %}
Total number of business seconds taken for all TPT SLAs fulfilled by this agent across all tickets on this day.
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_total_business_seconds_used_to_fulfill_trt %}
Total number of business seconds taken for all TRT SLAs fulfilled by this agent across all tickets on this day.
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_frt_still_unreplied_at_least_24_hours_after_breach %}
Number of tickets the agent has had an FRT REFLAG on this day. 
This means that the ticket breached FRT at least 24 hours ago and is still unreplied. Every day that the ticket remains unreplied will count as a flag towards the agent. 
The associated agent is the person who was assigned to the ticket at the end of the day that the flag happened.
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_nrt_still_unreplied_at_least_24_hours_after_breach %}
Number of tickets the agent has had an NRT REFLAG on this day. 
This means that the ticket breached NRT at least 24 hours ago and is still unreplied. Every day that the ticket remains unreplied will count as a flag towards the agent. 
The associated agent is the person who was assigned to the ticket at the end of the day that the flag happened.
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_tpt_still_unsolved_at_least_24_hours_after_breach %}
Number of tickets the agent has had a TPT REFLAG on this day.
This means that the ticket breached TPT at least 24 hours ago and is still unsolved. Every day that the ticket remains unsolved will count as a flag towards the agent.
The associated agent is the person who was assigned to the ticket at the end of the day that the flag happened.
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_frt_still_unreplied %}
Number of tickets the agent has had an FRT FLAG on this day. 
This means that the ticket has breached FRT and is still unreplied. The day of the FRT breach and every day that the ticket remains unreplied will count as a flag towards the agent. 
The associated agent is the person who was assigned to the ticket at the end of the day that the flag happened.
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_nrt_still_unreplied %}
Number of tickets the agent has had an NRT FLAG on this day. 
This means that the ticket has breached NRT and is still unreplied. The day of the NRT breach and every day that the ticket remains unreplied will count as a flag towards the agent. 
The associated agent is the person who was assigned to the ticket at the end of the day that the flag happened.
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_tpt_still_unsolved %}
Number of tickets the agent has had an TPT FLAG on this day. 
This means that the ticket has breached TPT and is still unsolved. The day of the TPT breach and every day that the ticket remains unsolved at the end of the day will count as a flag towards the agent. 
The associated agent is the person who was assigned to the ticket at the end of the day that the flag happened.
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_frt_breach %}
Number of tickets the agent has breached FRT on this day 
This means that the ticket has breached FRT on this day, even if it is now replied. 
The associated agent is the person who was assigned to the ticket at the time that the FRT breached.
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_nrt_breach %}
Number of tickets the agent has breached NRT on this day 
This means that the ticket has breached NRT on this day, even if it is now replied. 
The associated agent is the person who was assigned to the ticket at the time that the NRT breached.
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_tpt_breach %}
Number of tickets the agent has breached TPT on this day 
This means that the ticket has breached TPT on this day, even if it is now replied. 
The associated agent is the person who was assigned to the ticket at the time that the TPT breached.
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_trt_breach %}
Number of tickets the agent has breached TRT on this day 
This means that the ticket has breached TRT on this day, even if it is now replied. 
The associated agent is the person who was assigned to the ticket at the time that the TRT breached.
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__is_agent_active %}
Boolean to indicate if the agent is active on this day. 
This is true if the 'contract end date' of the agent is after this day.
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_public_comments %}
Number of public comments left by the agent across all tickets on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_internal_comments %}
Number of internal comments left by the agent across all tickets on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_escalations_to_zd %}
Number of escalations to ZD tickets made by this agent on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_escalations_to_jira %}
Number of escalations to Jira issues made by this agent on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_incorrect_escalations_to_zd %}
Number of escalations to ZD tickets that are declined (incorrect) made by this agent on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_incorrect_escalations_to_jira %}
Number of escalations to Jira issues that are declined (incorrect) made by this agent on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__jira_issues_with_csat %}
Number of Jira issues with CSAT scores on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__jira_issues_with_positive_csat %}
Number of Jira issues with CSAT scores of 4 or 5 on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__jira_issues_with_negative_csat %}
Number of Jira issues with CSAT scores of 1 or 2 on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__jira_issues_with_neutral_csat %}
Number of Jira issues with CSAT scores of 3 on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__jira_csat_total %}
Total of all CSAT scores this agent received on Jira on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__jira_avg_csat_score %}
Average of all CSAT scores this agent received on Jira on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__jira_issues_handled %}
Number of Jira issues handled by the agent on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_resolution_time_instances %}
Number of Zendesk tickets with a resolution time SLA instance for this agent on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_neutral_csat %}
Number of Zendesk tickets with CSAT scores of 3 on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_positive_csat %}
Number of Zendesk tickets with CSAT scores of 4 or 5 on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__manager_deel_work_email %}
Deel work email address of the agent's manager
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_next_reply_time_instances %}
Number of Zendesk tickets with a next reply time SLA instance for this agent on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_neutral_aisat %}
Number of Zendesk tickets with AISAT scores of 3 on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_first_reply_time_instances %}
Number of Zendesk tickets with a first reply time SLA instance for this agent on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_total_business_seconds_used_to_fulfill_rt %}
Total number of business seconds taken for all reply time SLAs fulfilled by this agent across all tickets on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_aisat %}
Number of Zendesk tickets with AISAT scores on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_aisat_total %}
Total of all AISAT scores this agent received on Zendesk on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_positive_aisat %}
Number of Zendesk tickets with AISAT scores of 4 or 5 on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_reply_time_instances %}
Number of Zendesk tickets with a reply time SLA instance for this agent on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_total_business_seconds_used_to_fulfill_speed_of_answer %}
Total number of business seconds taken for all speed of answer SLAs fulfilled by this agent across all tickets on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__hris_profile_id %}
Unique HRIS profile ID of the agent
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_requester_wait_time_instances %}
Number of Zendesk tickets with a requester wait time SLA instance for this agent on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_avg_aisat_score %}
Average of all AISAT scores this agent received on Zendesk on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_speed_of_answer_instances %}
Number of Zendesk tickets with a speed of answer SLA instance for this agent on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_negative_csat %}
Number of Zendesk tickets with CSAT scores of 1 or 2 on this day
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_negative_aisat %}
Number of Zendesk tickets with AISAT scores of 1 or 2 on this
{% enddocs %}