# dim_vendors

{% docs dim_vendors__unique_key %}
Unique identifier
{% enddocs %}

{% docs dim_vendors__has_submitted_any_candidate %}
Returns true if this vendor has submitted one or more candidates so far.
{% enddocs %}

{% docs dim_vendors__vendor_owner_organization_id %}
If an organization became a vendor - we create record in vendor table with reference to organization by organization_id. This is vendor record owner.
{% enddocs %}

{% docs dim_vendors__partner_organization_id %}
Id of organization with whom this vendor working with
{% enddocs %}

{% docs dim_vendors__count_of_requisitions_w_candidates %}
Total number of requisitions submitted by the Vendor with at least one candidate
{% enddocs %}
