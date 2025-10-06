# int_organization_zd_tickets_daily


{% docs int_organization_zd_tickets_daily__unique_key %}
Unique id for a record. A surrogate key created from date, organization, and business unit, and primary product code.
{% enddocs %}

{% docs int_organization_zd_tickets_daily__reporting_date %}
Day that the organization's Zendesk activity occurred
{% enddocs %}

{% docs int_organization_zd_tickets_daily__organization_id %}
Deel organization identifier, pulled from the ticket_linked_organization_id field in Zendesk.
{% enddocs %}

{% docs int_organization_zd_tickets_daily__zd_tickets_created %}
Number of Zendesk tickets created for an organization in a given time range. This does not include tickets with a 'deleted' status.
{% enddocs %}

{% docs int_organization_zd_tickets_daily__zd_tickets_reopened_by_end_user %}
Number of Zendesk tickets linked to an organization that were reopened by an end user in a given time range. 
Reopened by end user definition is:
user role who moved the ticket from solved to open is 'end user' or when no user is recorded AND end user left a comment after the reopening
{% enddocs %}

{% docs int_organization_zd_tickets_daily__zd_tickets_solved %}
Number of Zendesk tickets linked to the organization that were solved and NOT reopened in a given time frame.
{% enddocs %}

{% docs int_organization_zd_tickets_daily__zd_tickets_first_solved %}
Number of Zendesk tickets linked to the organization that were first solved n a given time frame. 
These tickets may be reopened.
{% enddocs %}

{% docs int_organization_zd_tickets_daily__zd_tickets_first_escalated %}
Number of Zendesk tickets escalated to the first assigned escalation agent in a given time range
{% enddocs %}

{% docs int_organization_zd_tickets_daily__zd_csat_total_score %}
Total score of all ZD CSATs for this organization on this day
{% enddocs %}

{% docs int_organization_zd_tickets_daily__zd_tickets_with_csat %}
Number of ZD tickets that have had a CSAT score.
{% enddocs %}

{% docs int_organization_zd_tickets_daily__zd_tickets_with_positive_csat %}
Number of ZD tickets that have had a CSAT score of 4 or 5.
{% enddocs %}

{% docs int_organization_zd_tickets_daily__zd_tickets_with_neutral_csat %}
Number of ZD tickets that have had a CSAT score of 3.
{% enddocs %}

{% docs int_organization_zd_tickets_daily__zd_tickets_with_negative_csat %}
Number of ZD tickets that have had a CSAT score of 1 or 2.
{% enddocs %}

{% docs int_organization_zd_tickets_daily__zd_frt_breaches %}
Number of ZD FRT breaches that have happened (no more than 1 per ticket)
{% enddocs %}

{% docs int_organization_zd_tickets_daily__zd_nrt_breaches %}
Number of ZD NRT breaches that have happened (can be more than 1 per ticket)
{% enddocs %}

{% docs int_organization_zd_tickets_daily__zd_trt_breaches %}
Number of ZD TRT breaches that have happened (can be more than 1 per ticket)
{% enddocs %}

{% docs int_organization_zd_tickets_daily__zd_tpt_breaches %}
Number of ZD TPT breaches that have happened (can be more than 1 per ticket)
{% enddocs %}

{% docs int_organization_zd_tickets_daily__zd_frt_instances %}
Number of times the ZD FRT SLA was applied to tickets for this org (no more than 1 per ticket)
{% enddocs %}

{% docs int_organization_zd_tickets_daily__zd_nrt_instances %}
Number of times the ZD NRT SLA was applied to tickets for this org (can be more than 1 per ticket)
{% enddocs %}

{% docs int_organization_zd_tickets_daily__zd_tpt_instances %}
Number of times the ZD TPT SLA was applied to tickets for this org (no more than 1 per ticket)
{% enddocs %}

{% docs int_organization_zd_tickets_daily__zd_trt_instances %}
Number of times the ZD TRT SLA was applied to tickets for this org (no more than 1 per ticket)
{% enddocs %}

{% docs int_organization_zd_tickets_daily__zd_total_business_seconds_used_to_fulfill_frt %}
Total number of seconds used to fulfill ZD FRT SLAs that are fulfilled in this time frame, on tickets linked to this org
{% enddocs %}

{% docs int_organization_zd_tickets_daily__zd_total_business_seconds_used_to_fulfill_nrt %}
Total number of seconds used to fulfill ZD NRT SLAs that are fulfilled in this time frame, on tickets linked to this org
{% enddocs %}

{% docs int_organization_zd_tickets_daily__zd_total_business_seconds_used_to_fulfill_tpt %}
Total number of seconds used to fulfill ZD TPT SLAs that are fulfilled in this time frame, on tickets linked to this org
{% enddocs %}

{% docs int_organization_zd_tickets_daily__zd_total_business_seconds_used_to_fulfill_trt %}
Total number of seconds used to fulfill ZD TRT SLAs that are fulfilled in this time frame, on tickets linked to this org
{% enddocs %}
