{% docs int_organization_spine_monthly__unique_key %}
Unique id for a record. A surrogate key created from date (month), organization, and business unit.
{% enddocs %}

{% docs int_organization_spine_monthly__date %}
Month of activity
{% enddocs %}

{% docs int_organization_spine_monthly__organization_month_key %}
Unique id for an organization and month combination.
{% enddocs %}

{% docs int_orgranization_spine_monthly__region %}
Region value from the country table, through organization's billing_country_code. The monthly perspective takes the most recent value within each month.
{% enddocs %}

{% docs int_orgranization_spine_monthly__sub_region %}
Sub region value from the country table, through organization's billing_country_code. The monthly perspective takes the most recent value within each month.
{% enddocs %}

{% docs int_orgranization_spine_monthly__segment %}
Company segment from salesforce account, only accounting for the value at end of month or most recent day in current month
{% enddocs %}
