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

{% docs int_requisitions__matched_talent_partners %}
Names of the talent partners that are matched with the given requsition. Talent partner is considered matched when the order form is signed(work_order_vendor_signed_at)
{% enddocs %}

{% docs int_requisitions__count_of_candidates_pending_approval %}
Number of candidates that are in pending approval status per requisition
{% enddocs %}
