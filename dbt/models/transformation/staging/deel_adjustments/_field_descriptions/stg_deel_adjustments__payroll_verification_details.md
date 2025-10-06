# stg_deel_adjustments__payroll_verification_details

{% docs stg_deel_adjustments__payroll_verification_details__adjustment_id %}
FK to adjustments
{% enddocs %}

{% docs stg_deel_adjustments__payroll_verification_details__payroll_verification_detail_id %}
public id for the table
{% enddocs %}

{% docs stg_deel_adjustments__payroll_verification_details__previous_adjustment_category_id %}
Reference to adjustment category to keep the original category in case to revert reclassification.
{% enddocs %}

{% docs stg_deel_adjustments__payroll_verification_details__reviewed_user_id %}
FK to Admin user reference of the last reviewer
{% enddocs %}

{% docs stg_deel_adjustments__payroll_verification_details__description %}
Description of selected escalation reason
{% enddocs %}

{% docs stg_deel_adjustments__payroll_verification_details__reason %}
Predefined escalation reason for the expense
{% enddocs %}

{% docs stg_deel_adjustments__payroll_verification_details__is_reviewed_by_ai %}
Flag that indicates if the review was done by AI
{% enddocs %}

{% docs stg_deel_adjustments__payroll_verification_details__status %}
Approval status of adjustment
{% enddocs %}

{% docs stg_deel_adjustments__payroll_verification_details__zendesk_ticket_link %}
Zendesk ticket link that is included by prm for future reference
{% enddocs %}

{% docs stg_deel_adjustments__payroll_verification_details__reviewed_at %}
Last reviewed date and time of the expense
{% enddocs %}
