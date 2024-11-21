{% docs deel_public_hris_workflows__id %}
hris workflow primary key
{% enddocs %}

{% docs deel_public_hris_workflows__oid %}
public unique identifier for the workflow without a sequential number
{% enddocs %}

{% docs deel_public_hris_workflows__organization_id %}
associates a workflow to an organization so the data will be queries only from this org
{% enddocs %}

{% docs deel_public_hris_workflows__name %}
the name of the workflow, should be unique per context
{% enddocs %}

{% docs deel_public_hris_workflows__description %}
the description of the workflow, what it does
{% enddocs %}

{% docs deel_public_hris_workflows__is_active %}
is the workflow active or not
{% enddocs %}

{% docs deel_public_hris_workflows__created_by %}
The profile id of the user who created the workflow
{% enddocs %}

{% docs deel_public_hris_workflows__modified_by %}
The profile id of the user who last modified the workflow
{% enddocs %}

{% docs deel_public_hris_workflows__last_triggered_at %}
last time the workflow was executed
{% enddocs %}

{% docs deel_public_hris_workflows__next_trigger_at %}
next time the workflow should be triggered, it is used to determine when we need to trigger it again in case of a REPEAT trigger.
{% enddocs %}

{% docs deel_public_hris_workflows__modified_at %}
last modification at
{% enddocs %}

{% docs deel_public_hris_workflows__created_at %}
date of assignment creation
{% enddocs %}

{% docs deel_public_hris_workflows__archived_at %}
date the workflow was archived
{% enddocs %}



