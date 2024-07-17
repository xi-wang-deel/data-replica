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

{% docs int_organization_zd_tickets_daily__zd_tickets_solved %}
TBD - to be reviewed by Central Ops team.
{% enddocs %}

{% docs int_organization_zd_tickets_daily__zd_tickets_first_escalated %}
Number of Zendesk tickets escalated to the first assigned escalation agent in a given time range
{% enddocs %}
