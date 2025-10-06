# int_requisitions

{% docs int_requisitions__has_any_candidate %}
Returns true if this requisition has one or more candidates associated with it.
{% enddocs %}

{% docs int_requisitions__count_of_candidates %}
Total number of candidates per requisition.
{% enddocs %}

{% docs int_requisitions__count_of_candidates_with_contract %}
Number of candidates with a contract per requisition.
{% enddocs %}

{% docs int_requisitions__active_assigned_partners %}
Names of the active talent partners assigned
{% enddocs %}

{% docs int_requisitions__count_of_candidates_pending_approval %}
Number of candidates that are in pending approval status per requisition
{% enddocs %}

{% docs int_requisitions__has_automatching_request %}
True if the given requistion has at least 1 automatching request for a vendor. Not all requests returns a result (a potential match)
{% enddocs %}

{% docs int_requisitions__has_automatching_result %}
True if the given requistion has at least 1 automatching request that returned a result for a potential matching vendor
{% enddocs %}

{% docs int_requisitions__count_of_accepted_automatching_suggestions %}
Number of accepted auto matching vendors for the given requisition
{% enddocs %}

{% docs int_requisitions__has_sales_touchpoint %}
True if an organization has a SF opportunity with Deel Talent as a product line item.
{% enddocs %}

{% docs stg_deel_vms__requisitions__has_comments %}
True if the requisition has any comments
{% enddocs %}

{% docs int_requisitions__has_comments_both_parties %}
True if the requisition has comments from both the client and the talent partner.
{% enddocs %}
