# fact_talent_partners

{% docs fact_talent_partners__unique_key %}
Unique identifier
{% enddocs %}

{% docs fact_talent_partners__has_submitted_any_candidate %}
Returns true if this vendor has submitted one or more candidates so far.
{% enddocs %}

{% docs fact_talent_partners__talent_partner_organization_id %}
If an organization became a vendor - we create record in vendor table with reference to the organization by organization_id. This is vendor record owner.
{% enddocs %}

{% docs fact_talent_partners__organization_id %}
Id of organization with whom this vendor working with
{% enddocs %}

{% docs fact_talent_partners__count_of_requisitions_w_candidates %}
Total number of requisitions submitted by the Vendor with at least one candidate
{% enddocs %}

{% docs fact_talent_partners__count_of_requisitions %}
Total number of requisitions submitted by the Vendor
{% enddocs %}

{% docs fact_talent_partners__count_of_active_requisitions %}
Number of active requisitions submitted by the Vendor.
{% enddocs %}
