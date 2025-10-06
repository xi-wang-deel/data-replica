 # int_adjustments

{% docs int_adjustments__adjuster_unique_key %}
Surrogate Key - adjustments_id, amount, date_of_adjustment
{% enddocs %}

{% docs int_adjustments__adjuster_profile_id %}
reference to adjuster profile.
{% enddocs %}

{% docs int_adjustments__adjustment_category_group_id %}
Reference to adjustment category group.
{% enddocs %}

{% docs int_adjustments__adjustment_category_id %}
Reference to adjustment type.
{% enddocs %}

{% docs int_adjustments__adjustments_id %}
Sequential primary key for the table.
{% enddocs %}

{% docs int_adjustments__contract_oid %}

{% enddocs %}

{% docs int_adjustments__organization_id %}
Organization that owns the category. External reference for organization table.
{% enddocs %}

{% docs int_adjustments__payroll_event_adjustment_id %}
Sequential primary key for the table.
{% enddocs %}

{% docs int_adjustments__adjuster_type %}

{% enddocs %}

{% docs int_adjustments__adjustment_category_label %}

{% enddocs %}

{% docs int_adjustments__adjustment_status %}

{% enddocs %}

{% docs int_adjustments__adjustment_title %}

{% enddocs %}

{% docs int_adjustments__category_group_label %}

{% enddocs %}

{% docs int_adjustments__contract_type %}
Type of contract that can use the category.
{% enddocs %}

{% docs int_adjustments__date_of_adjustment %}

{% enddocs %}

{% docs int_adjustments__original_currency %}

{% enddocs %}

{% docs int_adjustments__unique_key %}

{% enddocs %}

{% docs int_adjustments__created_at %}
Timestamp of when the record was created.
{% enddocs %}

{% docs int_adjustments__updated_at %}
Timestamp of when the record was updated.
{% enddocs %}

{% docs int_adjustments__adjustment_at %}
Timestamp of when the adjustment was done.
{% enddocs %}

{% docs int_adjustments__is_last_verification_done_by_ai %}
boolean field - was the verification done by AI
{% enddocs %}

{% docs int_adjustments__last_verification_description %}
latest record within verification table for verification description
{% enddocs %}

{% docs int_adjustments__last_verification_escalation_description %}
latest record within verification table for escalation description
{% enddocs %}

{% docs int_adjustments__last_verification_escalation_reason %}
latest record within verification table for verification escalation reason
{% enddocs %}

{% docs int_adjustments__last_verification_reason %}
latest record within verification table for verification reason
{% enddocs %}

{% docs int_adjustments__last_verification_status %}
latest record within verification table for status 
{% enddocs %}

{% docs int_adjustments__decline_reason %}
Reason for the declinement of the adjustment. Only applicable when status = DENIED
{% enddocs %}

{% docs int_adjustments__last_verifier_email %}
latest record within verification table for last verifier email
{% enddocs %}

{% docs int_adjustments__last_verified_by_user_id %}
latest record within verification table for user verifying adjustment
{% enddocs %}

{% docs int_adjustments__last_verified_at %}
latest record within verification table for verified date
{% enddocs %}

{% docs int_adjustments__amount_usd %}
Conversion of local currency to adjustment amount in USD using the created date = fx conversion date
{% enddocs %}

{% docs int_adjustments__deel_adjustment_category_id %}
Reference to deel adjustment category when creating custom categories
{% enddocs %}

{% docs int_adjustments__ai_category_regulation_bopt_action %}
Category regulation BOPT action
{% enddocs %}

{% docs int_adjustments__is_document_validated_by_ai %}
True when document was validated by AI
{% enddocs %}

{% docs int_adjustments__original_currency_amount %}
Amount in original currency of adjustment for when it was not the contract currency
{% enddocs %}

{% docs int_adjustments__contract_currency_amount %}
Amount of adjustment on contract currency
{% enddocs %}

{% docs int_adjustments__count_adjustment_attachments %}
The number of adjustment attachments (documents). 
{% enddocs %}

{% docs int_adjustments__adjustments_compliance_issues %}
List aggregating the different types of compliance issues for the adjustment
{% enddocs %}

{% docs int_adjustments__adjustments_ocr_issues %}
List aggregating the different types of OCR issues for the adjustment
{% enddocs %}

{% docs int_adjustments__hours_from_client_review_to_bop_verification_or_now %}
Time from review creation to the first BOP verification. If first BOP verification hasn't happened yet but adjustment is in progress, time is calculated using the current timestamp instead of the review creation time.
{% enddocs %}

{% docs int_adjustments__hours_from_client_review_to_first_bop_verification %}
Time from review creation to the first BOP verification.
{% enddocs %}

{% docs int_adjustments__hours_from_client_review_to_last_bop_verification %}
Time from review creation to the last BOP verification.
{% enddocs %}

{% docs int_adjustments__hours_from_client_review_to_approval_or_now %}
Time from review creation to the first approval. If approval hasn't happened yet but adjustment is in progress, time is calculated using the current timestamp instead of the review creation time.
{% enddocs %}

{% docs int_adjustments__hours_from_ready_to_followup_review_to_approval_or_now %}
Time from follow up review to approval. If follow up review hasn't happened yet and it hasn't been approved by BOP, time is calculated using the current timestamp instead of the last verification time.
{% enddocs %}

{% docs int_adjustments__is_awaiting_1st_review %}
Flags if the adjustment is waiting for a first review
{% enddocs %}

{% docs int_adjustments__is_awaiting_2nd_review %}
Flags if the adjustment is waiting for a second review, in case the first one required clarification.
{% enddocs %}

{% docs int_adjustments__is_bop_sla_breached %}
True if hours_from_client_review_to_bop_verification_or_now > 72
{% enddocs %}

{% docs int_adjustments__is_followup_review_sla_breached %}
True if hours_from_ready_to_followup_review_to_approval_or_now > 24
{% enddocs %}

