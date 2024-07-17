{% docs int_organization_golden_deel_monthly__unique_key %}
Unique id for a record. A surrogate key created from month, organization, and business unit, and primary product code.
{% enddocs %}

{% docs int_organization_golden_deel_monthly__reporting_month %}
The month that the organization had Golden Deel activity. We record history each day for Golden Deel, so this is the moment of capturing an organization's state. 
{% enddocs %}

{% docs int_organization_golden_deel_monthly__is_organization_golden %}
Boolean field displaying TRUE when an organization is "Golden" on the final day of the month.
{% enddocs %}

{% docs int_organization_golden_deel_monthly__golden_deel_points %}
Total Golden Deel points for an organization on the final day of the month.
{% enddocs %}
