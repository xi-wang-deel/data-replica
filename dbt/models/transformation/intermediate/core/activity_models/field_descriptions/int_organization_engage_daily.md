## int_organization_engage_daily

{% docs int_organization_engage_daily__unique_key %}
Unique id for a record. A surrogate key created from date, organization, and business unit, and primary product code.
{% enddocs %}

{% docs int_organization_engage_daily__reporting_date %}
Day that the organization's engage activity occurred
{% enddocs %}

{% docs int_organization_engage_daily__organization_id %}
Deel organization identifier, sources from the deel_engage.plugin_installations dataset
{% enddocs %}

{% docs int_organization_engage_daily__engage_plugins_active_daily %}
Total number of plugins with a status = active on a given day
{% enddocs %}
