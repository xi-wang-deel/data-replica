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

-- TAX REDUCTION
{% docs stg_deel_eor_experience_tax_reduction__tax_reduction_id %}
Primary key for tax_reduction table
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__tax_reduction_rule_id %}
Foreign key to tax_reduction_rule table
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__eor_contract_id %}
External key to deel "EORContracts"
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__invoice_id %}
Foreign key to invoices table
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__application_status %}
Status of a tax reduction application
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__client_confirmed_data %}
Information if client confirmed the tax reduction.

Values:
-YES
-NO
-YES_WITH_SALARY_CAP
-YES_WITHOUT_SALARY_CAP
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__has_client_confirmed %}
Flag indicating whether client confirmed tax reduction.
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__has_employee_confirmed %}
Flag indicating whether employee confirmed tax reduction.
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__slack_sent_at %}
Timestamp when slack notification was sent
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__email_sent_at %}
Timestamp when email notification was sent
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__employee_confirmed_at %}
Timestamp when employee confirmed tax reduction
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__created_at %}
Timestamp when tax reduction record was created
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__deleted_at %}
Timestamp when record was deleted
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__application_status_updated_at %}
Timestamp when application status was updated
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__client_confirmed_at %}
Timestamp when client confirmed tax reduction
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__updated_at %}
Timestamp when tax reduction record was last updated
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__slack_in_progress_sent_at %}
Timestamp when slack in progress notification was sent
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__client_status %}
What is the client status on tax reduction
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__employee_status %}
What is the employee status on tax reduction
{% enddocs %}





