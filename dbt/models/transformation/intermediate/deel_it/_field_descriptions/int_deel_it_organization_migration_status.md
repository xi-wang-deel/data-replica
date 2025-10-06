# int_deel_it_organization_migration_status

{% docs int_deel_it_organization_migration_status__deel_organization_id %}
The Deel platform organization ID for this record.
{% enddocs %}

{% docs int_deel_it_organization_migration_status__hofy_organization_id %}
The unique identifier for the organization (from Hofy's schema).
{% enddocs %}

{% docs int_deel_it_organization_migration_status__organization_uuid %}
The UUID for the organization (from the Hofy/Deel IT system).
{% enddocs %}

{% docs int_deel_it_organization_migration_status__daily_date %}
The specific date for which the status snapshot is valid.
{% enddocs %}

{% docs int_deel_it_organization_migration_status__organization_created_at %}
The timestamp when the organization was first created in either the Deel or Hofy system.
{% enddocs %}

{% docs int_deel_it_organization_migration_status__deel_it_activated_at %}
The timestamp when the organization was officially activated on the Deel IT platform. NULL if not yet activated.
{% enddocs %}

{% docs int_deel_it_organization_migration_status__daily_migration_status %}
The calculated migration status of the organization for that specific day.
{% enddocs %}

{% docs int_deel_it_organization_migration_status__is_deel_it_enabled %}
The current boolean flag indicating if the organization is enabled on Deel IT.
{% enddocs %}

{% docs int_deel_it_organization_migration_status__first_terms_and_conditions_name %}
The name of the first version of Terms & Conditions the organization agreed to.
{% enddocs %}

{% docs int_deel_it_organization_migration_status__latest_terms_and_conditions_name %}
The name of the most recent version of Terms & Conditions the organization has agreed to.
{% enddocs %}

