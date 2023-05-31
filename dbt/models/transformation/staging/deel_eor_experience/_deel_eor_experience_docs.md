{% docs deel_eor_experience_one_off_payments__one_off_payment_id %}
Unique id for each row
{% enddocs %}

{% docs deel_eor_experience_one_off_payments__invoice_id %}
Invoice id generated for one-off payment
{% enddocs %}

{% docs deel_eor_experience_one_off_payments__eor_contract_id %}
External key to deel "EORContracts"
{% enddocs %}

{% docs deel_eor_experience_one_off_payments__submitted_by_profile_id %}
External key to deel "profile", id of the user who submitted
{% enddocs %}

{% docs deel_eor_experience_one_off_payments__status %}
Status related to one off situation
{% enddocs %}

{% docs deel_eor_experience_one_off_payments__is_active %}
An active payment means it is the current to be paid. Can only have one active per contract.
{% enddocs %}

{% docs deel_eor_experience_one_off_payments__estimated_payday %}
Estimated date when it will be paid. Submitted_at + EOR.oneOffPaymentBuffer
{% enddocs %}

{% docs deel_eor_experience_one_off_payments__deel_reviewed_at %}
Date when it has been reviewed by Deel
{% enddocs %}

{% docs deel_eor_experience_one_off_payments__submitted_at %}
Date when it has been submitted
{% enddocs %}
