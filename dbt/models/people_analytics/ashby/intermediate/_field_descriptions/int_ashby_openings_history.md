# int_ashby_openings_history

{% docs int_ashby_openings_history__author_id %}
The ID of the person who created or authored the record
{% enddocs %}

{% docs int_ashby_openings_history__author_name %}
The name of the person who created or authored the record
{% enddocs %}

{% docs int_ashby_openings_history__author_global_role %}
The role of the person who created or authored the record, e.g. INTERVIEWER, ORGANIZATION_ADMIN
{% enddocs %}

{% docs int_ashby_openings_history__state_changed_by %}
The name of the person who changed the state of the opening
{% enddocs %}

{% docs int_ashby_openings_history__state_changed_by_global_role %}
The role of the person who changed the state of the opening, e.g. INTERVIEWER, ORGANIZATION_ADMIN
{% enddocs %}

{% docs int_ashby_openings_history__opening_last_state %}
The most recent state of the opening. For each row for the same opening id, regarless of the opening history id, the value will be the same
{% enddocs %}

{% docs int_ashby_openings_history__opening_state %}
The state of the opening related to the opening history id
{% enddocs %}

{% docs int_ashby_openings_history__sequence_number %}
The sequence number of the related opening id, where the number 1 means the first registered record of the opening id, 2 means the second and so forth
{% enddocs %}

{% docs int_ashby_openings_history__hc_type %}
The type of the headcount, e.g. Backfill, Exceptional, Net New
{% enddocs %}

{% docs int_ashby_openings_history__identifier %}
The identifier of the opening in Ashby
{% enddocs %}
