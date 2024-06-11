# stg_stripe_deel__disputes

{% docs stg_stripe_deel__disputes__stripe_dispute_id %}
Primary key
{% enddocs %}

{% docs stg_stripe_deel__disputes__stripe_charge_id %}
Link to stripe charges table
{% enddocs %}

{% docs stg_stripe_deel__disputes__connected_account_id %}
Link to stripe accounts table
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_duplicate_charge_id %}
Dispute evidence link to stripe charge table if duplicate charge
{% enddocs %}

{% docs stg_stripe_deel__disputes__balance_transaction %}
Link to stripe balance transaction table
{% enddocs %}

{% docs stg_stripe_deel__disputes__currency %}
Currency of transaction
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_access_activity_log %}
json of evidence dispute info
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_billing_address %}
Id of evidence billing address
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_cancellation_policy %}
null
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_cancellation_policy_disclosure %}
null
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_cancellation_rebuttal %}
null
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_customer_communication %}
Customer comms regarding dispute
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_customer_email_address %}
Dispute evidence customer email
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_customer_name %}
Dispute evidence customer name
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_customer_purchase_ip %}
Dispute evidence customer IP address
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_customer_signature %}
Dispute evidence customer signature
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_duplicate_charge_documentation %}
Dispute evidence documentation if duplicate charge
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_duplicate_charge_explanation %}
Dispute evidence explanation if duplicate charge
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_product_description %}
Dispute evidence for correct charge
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_receipt %}
Dispute evidence receipt
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_refund_policy %}
Dispute evidence providers standard refund policy
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_refund_policy_disclosure %}
Dispute evidence providers disclosure of standard refund policy
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_refund_refusal_explanation %}
Dispute evidence reason for refusal of refund
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_service_date %}
Date of dispute evidence sent
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_service_documentation %}
Dispute evidence sent documentation
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_shipping_address %}
Dispute evidence shipping address
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_shipping_carrier %}
Dispute evidence shipping carrier
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_shipping_date %}
Dispute evidence shipping date
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_shipping_documentation %}
Dispute evidence shipping documentation
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_shipping_tracking_number %}
Dispute evidence tracking number
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_uncategorized_file %}
Dispute evidence files
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_uncategorized_text %}
Dispute evidence reasons
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_details_due_by %}
Dispute evidence upload due date
{% enddocs %}

{% docs stg_stripe_deel__disputes__reason %}
Reason for dispute
{% enddocs %}

{% docs stg_stripe_deel__disputes__status %}
'lost', or 'warning_closed
{% enddocs %}

{% docs stg_stripe_deel__disputes__amount %}
Amount of transaction
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_details_submission_count %}
evidence_details_submission_count
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_details_has_evidence %}
True/False
{% enddocs %}

{% docs stg_stripe_deel__disputes__evidence_details_past_due %}
True/False
{% enddocs %}

{% docs stg_stripe_deel__disputes__is_charge_refundable %}
True/False
{% enddocs %}

{% docs stg_stripe_deel__disputes__is_livemode %}
True/False, is transaction performed live (production)
{% enddocs %}

{% docs stg_stripe_deel__disputes__created_at %}
Timestamp when the dispute was created
{% enddocs %}
