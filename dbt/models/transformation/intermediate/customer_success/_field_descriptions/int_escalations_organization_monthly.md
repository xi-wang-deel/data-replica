# int_escalations_organization_monthly

{% docs int_escalations_organization_monthly__unique_key %}
Unique key of the model. Granular to Issue Creation Month & Organization ID
{% enddocs %}

{% docs int_escalations_organization_monthly__organization_id %}
Unique organization identifier (internal).
{% enddocs %}

{% docs int_escalations_organization_monthly__total_escalations %}
Total count of escalations created on the Reporting Month.
{% enddocs %}

{% docs int_escalations_organization_monthly__cumulative_total_escalations_6m_rolling %}
Total count of escalations created within 6 months (and including) of the Reporting Month.
{% enddocs %}

{% docs int_escalations_organization_monthly__open_escalations %}
Total count of escalations that are still open as of the current date.
{% enddocs %}

{% docs int_escalations_organization_monthly__closed_escalations %}
Total count of escalations that are closed as of the current date.
{% enddocs %}

{% docs int_escalations_organization_monthly__total_days_to_close %}
Total number of days that it takes to close escalations (difference between sla_starting_timer and resolved_at) - used as an auxiliary field when calculating avg_days_to_close.
{% enddocs %}

{% docs int_escalations_organization_monthly__avg_days_to_close %}
Average number of days that it takes to close an escalation (average difference between sla_starting_timer and resolved_at).
{% enddocs %}

{% docs int_escalations_organization_monthly__issue_creation_month %}
Month when the issues were created.
{% enddocs %}