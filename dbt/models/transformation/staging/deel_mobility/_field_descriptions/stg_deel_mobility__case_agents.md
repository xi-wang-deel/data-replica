# stg_deel_mobility__case_agents

{% docs stg_deel_mobility__case_agents__id %}
Primary key for the case agent record.
{% enddocs %}

{% docs stg_deel_mobility__case_agents__organization_id %}
The organization ID to which the creation setting belongs inside the public schema. This is a foreign key to the public.organizations table.
{% enddocs %}

{% docs stg_deel_mobility__case_agents__agent_id %}
Foreign key of the agent assigned to the case.
{% enddocs %}

{% docs stg_deel_mobility__case_agents__case_id %}
Foreign key of the case associated with the agent.
{% enddocs %}

{% docs stg_deel_mobility__case_agents___fivetran_deleted %}
A boolean flag indicating whether the record has been deleted in the source system.
{% enddocs %}

{% docs stg_deel_mobility__case_agents__created_at %}
Creation date of the row in the source system.
{% enddocs %}

{% docs stg_deel_mobility__case_agents___fivetran_synced %}
The timestamp when the record was last synced by Fivetran.
{% enddocs %}

{% docs stg_deel_mobility__case_agents__updated_at %}
Update date of the row in the source system.
{% enddocs %}