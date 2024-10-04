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

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_frt_still_unreplied %}
Number of times the agent has had an FRT reflag on this day. This means the agent was assigned to the ticket at the end of the day that the reflag happens. This does not include the first day that the FRT breached.
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_nrt_still_unreplied %}
Number of times the agent has had an NRT reflag on this day. This means the agent was assigned to the ticket at the end of the day that the reflag happens. This does not include the first day that the NRT breached.
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_3_days_still_unreplied %}
Number of times the agent has had a 3 days unreplied reflag on this day. This means the agent was assigned to the ticket at the end of the day that the reflag happens. This does not include the first day that the ticket was flagged as unreplied for 3 days.
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__zd_tickets_with_5_days_still_unsolved %}
Number of times the agent has had a 5 days unsolved reflag on this day. This means the agent was assigned to the ticket at the end of the day that the reflag happens. This does not include the first day that the ticket was flagged as unsolved after 5 days.
{% enddocs %}

{% docs int_core_ops_agent_daily_activity__is_agent_active %}
Boolean to indicate if the agent is active on this day. 
This is true if the 'contract end date' of the agent is after this day.
{% enddocs %}
