# int_zendesk_support_deel__support_case_metrics

{% docs int_zendesk_support_deel__support_case_metrics__first_reply_time_business_minutes %}
The number of business minutes (excluding weekends) needed to fulfill the first case of 'first_reply_time' across all the tickets linked to the support case.
This is not necessarily the root ticket, as if the FRT was not triggered on the root ticket, and instead escalated straight away, then it takes first time it was triggered.
{% enddocs %}

{% docs int_zendesk_support_deel__support_case_metrics__first_reply_time_business_seconds %}
The number of business seconds (excluding weekends) needed to fulfill the first case of 'first_reply_time' across all the tickets linked to the support case.
This is not necessarily the root ticket, as if the FRT was not triggered on the root ticket, and instead escalated straight away, then it takes first time it was triggered.
{% enddocs %}

{% docs int_zendesk_support_deel__support_case_metrics__first_reply_time_calendar_minutes %}
The number of calendar minutes (including weekends) needed to fulfill the first case of 'first_reply_time' across all the tickets linked to the support case.
This is not necessarily the root ticket, as if the FRT was not triggered on the root ticket, and instead escalated straight away, then it takes first time it was triggered.
{% enddocs %}

{% docs int_zendesk_support_deel__support_case_metrics__first_reply_time_calendar_seconds %}
The number of calendar seconds (including weekends) needed to fulfill the first case of 'first_reply_time' across all the tickets linked to the support case.
This is not necessarily the root ticket, as if the FRT was not triggered on the root ticket, and instead escalated straight away, then it takes first time it was triggered.
{% enddocs %}

{% docs int_zendesk_support_deel__support_case_metrics__next_reply_time_instances %}
The number of next reply time instances triggered across the support case.
{% enddocs %}

{% docs int_zendesk_support_deel__support_case_metrics__next_reply_time_tickets_involved %}
The number of tickets across the support case where the next reply time was triggered
{% enddocs %}

{% docs int_zendesk_support_deel__support_case_metrics__processing_time_business_minutes %}
If this support case only includes one ticket, then it is the number of business minutes for 'requester_wait_time'.
However, for multi ticket cases, it is the total number of business minutes (excluding weekends) used to fulfill the 'agent_work_time' metric across all linked tickets.
This is the total amount of time that the linked tickets spend in Open or New.
{% enddocs %}

{% docs int_zendesk_support_deel__support_case_metrics__processing_time_business_seconds %}
If this support case only includes one ticket, then it is the number of business seconds for 'requester_wait_time'.
However, for multi ticket cases, it is the total number of business seconds (excluding weekends) used to fulfill the 'agent_work_time' metric across all linked tickets.
This is the total amount of time that the linked tickets spend in Open or New.
{% enddocs %}

{% docs int_zendesk_support_deel__support_case_metrics__processing_time_calendar_minutes %}
If this support case only includes one ticket, then it is the number of calendar minutes for 'requester_wait_time'.
However, for multi ticket cases, it is the total number of calendar minutes (including weekends) used to fulfill the 'agent_work_time' metric across all linked tickets.
This is the total amount of time that the linked tickets spend in Open or New.
{% enddocs %}

{% docs int_zendesk_support_deel__support_case_metrics__processing_time_calendar_seconds %}
If this support case only includes one ticket, then it is the number of calendar seconds for 'requester_wait_time'.
However, for multi ticket cases, it is the total number of calendar seconds (including weekends) used to fulfill the 'agent_work_time' metric across all linked tickets.
This is the total amount of time that the linked tickets spend in Open or New.
{% enddocs %}

{% docs int_zendesk_support_deel__support_case_metrics__processing_time_tickets_involved %}
The number of tickets across the support case where the agent work time was triggered
{% enddocs %}

{% docs int_zendesk_support_deel__support_case_metrics__time_to_close_business_minutes %}
Number of business minutes (excluding weekends) from when the first ticket in the support case was created, until the last one was solved.
{% enddocs %}

{% docs int_zendesk_support_deel__support_case_metrics__time_to_close_business_seconds %}
Number of business seconds (excluding weekends) from when the first ticket in the support case was created, until the last one was solved.
{% enddocs %}

{% docs int_zendesk_support_deel__support_case_metrics__time_to_close_calendar_minutes %}
Number of calendar minutes (including weekends) from when the first ticket in the support case was created, until the last one was solved.
{% enddocs %}

{% docs int_zendesk_support_deel__support_case_metrics__time_to_close_calendar_seconds %}
Number of calendar seconds (including weekends) from when the first ticket in the support case was created, until the last one was solved.
{% enddocs %}

{% docs int_zendesk_support_deel__support_case_metrics__total_next_reply_time_business_minutes %}
Total number of business minutes (excluding weekends) used to fulfill all next reply time instances across the support case.
This is manually calculated by looking at the order of public comments across all tickets.
{% enddocs %}

{% docs int_zendesk_support_deel__support_case_metrics__total_next_reply_time_business_seconds %}
Total number of business seconds (excluding weekends) used to fulfill all next reply time instances across the support case.
This is manually calculated by looking at the order of public comments across all tickets.
{% enddocs %}

{% docs int_zendesk_support_deel__support_case_metrics__total_next_reply_time_calendar_minutes %}
Total number of calendar minutes (including weekends) used to fulfill all next reply time instances across the support case.
This is manually calculated by looking at the order of public comments across all tickets.
{% enddocs %}

{% docs int_zendesk_support_deel__support_case_metrics__total_next_reply_time_calendar_seconds %}
Total number of calendar seconds (including weekends) used to fulfill all next reply time instances across the support case.
This is manually calculated by looking at the order of public comments across all tickets.
{% enddocs %}

