## int_organization_extra_monthly

{% docs int_organization_extra_monthly__unique_key %}
Unique id for a record. A surrogate key created from month, organization_id.
{% enddocs %}

{% docs int_organization_extra_monthly__reporting_month %}
Month that the organization's product activity occurred
{% enddocs %}

{% docs int_organization_extra_monthly__organization_id %}
Deel organization identifier from organization table
{% enddocs %}

{% docs int_organization_extra_monthly__has_equity_integration_active_monthly %}
Shows true if there is any equity integration active in a given month
{% enddocs %}

{% docs int_organization_extra_monthly__is_eor_equity_enabled_as_direct_grant_monthly %}
Shows true if the organization is enabled for eor equity as direct grant on a given month
{% enddocs %}

{% docs int_organization_extra_monthly__is_eor_equity_enabled_as_deel_grant_monthly %}
Shows true if the organization is enabled for eor equity as deel grant on a given month
{% enddocs %}

{% docs int_organization_extra_monthly__is_eor_equity_enabled_monthly %}
Shows true if the organization is enabled for any eor equity (deel or direct grant) on a given month
{% enddocs %}
