# int_deel_it_organization_adoption

{% docs int_deel_it_organization_adoption__unique_key %}
Surrogate key combining organization_id and organization_tier for unique identification
{% enddocs %}

{% docs int_deel_it_organization_adoption__organization_id %}
Unique identifier for the organization in the Deel IT system
{% enddocs %}

{% docs int_deel_it_organization_adoption__deel_organization_id %}
Unique identifier for the organization in the Deel system, used for cross-platform mapping
{% enddocs %}

{% docs int_deel_it_organization_adoption__deel_it_activated_date %}
Date when Deel IT integration was activated for the organization
{% enddocs %}

{% docs int_deel_it_organization_adoption__is_deel_it_enabled %}
Boolean flag indicating whether Deel IT integration is currently enabled for the organization
{% enddocs %}

{% docs int_deel_it_organization_adoption__organization_tier %}
Current tier status of the organization (Free or Paid)
{% enddocs %}

{% docs int_deel_it_organization_adoption__tier_transition_date %}
Date when the organization's tier status was transitioned (e.g., from Free to Paid)
{% enddocs %}

{% docs int_deel_it_organization_adoption__first_order_date %}
Date of the first order placed by the organization
{% enddocs %}

{% docs int_deel_it_organization_adoption__adoption_date %}
The effective adoption date, calculated as the first order date or tier transition date, whichever comes first
{% enddocs %}


{% docs int_deel_it_organization_adoption__valid_to_date %}
SCD2-style valid end date for the adoption record. Represents the day before the next adoption date for the same organization, or NULL for the most recent record. Used to prevent overlapping date ranges when joining with downstream models.
{% enddocs %}

{% docs int_deel_it_organization_adoption__has_ever_ordered_free_tier %}
Boolean flag indicating whether the organization has ever placed an order while on the free tier
{% enddocs %}
