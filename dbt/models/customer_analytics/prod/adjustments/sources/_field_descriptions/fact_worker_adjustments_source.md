# fact_worker_adjustments_source

{% docs fact_worker_adjustments_source__adjustment_id %}
Unique identifier of the adjustment (expense)
{% enddocs %}

{% docs fact_worker_adjustments_source__invoice_paid %}
Flag indicating if corresponding invoice has been paid
{% enddocs %}

{% docs fact_worker_adjustments_source__adjustment_cycle %}
Date range indicating the payroll cycle in which the adjustment was made
{% enddocs %}

{% docs fact_worker_adjustments_source__adjustment_title %}
Title of adjustment/expense
{% enddocs %}

{% docs fact_worker_adjustments_source__adjustment_type %}
Type of adjustment/expense
{% enddocs %}

{% docs fact_worker_adjustments_source__amount %}
Adjustment amount
{% enddocs %}

{% docs fact_worker_adjustments_source__approvers_required %}
Number of approvers required for the adjustment/expense
{% enddocs %}

{% docs fact_worker_adjustments_source__category %}
Specific category of adjustment/expense
{% enddocs %}

{% docs fact_worker_adjustments_source__category_group %}
Category group (or "general" category) of adjustment/expense
{% enddocs %}

{% docs fact_worker_adjustments_source__description %}
Description of adjustment/expense
{% enddocs %}

{% docs fact_worker_adjustments_source__is_recurring %}
Flag indicating if adjustment is recurring
{% enddocs %}

{% docs fact_worker_adjustments_source__payroll_entity_name %}
Name of the legal entity handling adjustments/payroll
{% enddocs %}

{% docs fact_worker_adjustments_source__reviewed_by %}
Name of the reviewer of the adjustment/expense
{% enddocs %}

{% docs fact_worker_adjustments_source__status %}
Status of the adjustment relative to payroll cycles. Possible values include:

approved
denied
disburse_scheduled
pending
reimbursed
under_review

{% enddocs %}

{% docs fact_worker_adjustments_source__submitted_by %}
Name of person who submitted the adjustment/expense
{% enddocs %}

{% docs fact_worker_adjustments_source__vendor %}
Name of vendor of the expense (i.e. if the expense is a reimbursement for an item, the vendor of the item)
{% enddocs %}

{% docs fact_worker_adjustments_source__created_at %}
Timestamp when adjustment request was created
{% enddocs %}

{% docs fact_worker_adjustments_source__submitted_by_deel_people_id %}
Deel People ID of the worker who submitted the Adjustment. Only available if this person is on Deel.
{% enddocs %}

{% docs fact_worker_adjustments_source__reviewed_by_deel_people_id %}
Deel People ID of the worker who reviewed the Adjustment. Only available if this person is on Deel.
{% enddocs %}