# stg_deel_public__payslips

{% docs deel_public__payslips_payslip_id %}
PK showing the unique id of each row
{% enddocs %}

{% docs deel_public__payslips_payroll_package_id %}
FK to payroll package table 
{% enddocs %}

{% docs deel_public__payslips_eor_contract_id %}
Foreign key to eor contract table
{% enddocs %}

{% docs deel_public__payslips_employee_profile_id %}
FK to profile table for employee
{% enddocs %}

{% docs deel_public__payslips_global_payroll_details_id %}
{% enddocs %}

{% docs deel_public__payslips_global_payroll_contract_id %}
Reference to contract id for global_payroll type contracts
{% enddocs %}

{% docs deel_public__payslips_rejected_by_user_id %}
ID of the user who rejected payslips
{% enddocs %}

{% docs deel_public__payslips_uploader_user_id %}
ID of the user who uploaded payslips
{% enddocs %}

{% docs deel_public__payslips_publisher_user_id %}
ID of the user who published payslips
{% enddocs %}

{% docs deel_public__payslips_from_date %}
Payslip payroll cycle start date
{% enddocs %}

{% docs deel_public__payslips_to_date %}
Payslip payroll cycle end date
{% enddocs %}

{% docs deel_public__payslips_filename %}
{% enddocs %}

{% docs deel_public__payslips_payslip_status %}
Payslip status
{% enddocs %}

{% docs deel_public__payslips_rejected_reason %}
The reason for rejecting payslip
{% enddocs %}

{% docs deel_public__payslips_payslip_rejected_at %}
Payslip rejection date
{% enddocs %}

{% docs deel_public__payslips_payslip_uploaded_at %}
Payslip uploaded date. It is usually the same value as the created_at field 
{% enddocs %}

{% docs deel_public__payslips_payslip_published_at %}
Date of publication of payslip. When null comes directly from the database, the updated date is taken into account when the status is published
{% enddocs %}

{% docs deel_public__payslips_payslip_created_at %}
Payslip created date. It is usually the same value as the uploaded_at field
{% enddocs %}

{% docs deel_public__payslips_payroll_event_external_id %}
Reference to EMS payroll event id. It is a FK for payroll tables
{% enddocs %}

{% docs deel_public__payslips_peo_contract_id %}
Reference to contract id for peo_contract type contracts
{% enddocs %}

{% docs deel_public__payslips_hris_contract_id %}
Reference to contract id for hris type contracts
{% enddocs %}

{% docs deel_public__payslips_payroll_event_external_type %}
The type of the event referenced by payroll_event_external_id
{% enddocs %}

{% docs deel_public__payslips_schedule_publishing_date %}
Date to schedule the publishing of the payslip
{% enddocs %}

{% docs deel_public__payslips_ai_approval_matched_on%}
The ID that AI approval to match the payslip. E.g, oid
{% enddocs %}

{% docs deel_public__payslips_is_payslip_ai_validated %}
TRUE if the payslip passed AI approval validation. To be validated = TRUE, the payslip has to have all three passed checks from gross_amount_matches, net_payment_matches, pay_cycle_matches
{% enddocs %}

{% docs deel_public__payslips_ai_invalidation_reason %}
metadata on ai invalidation reason
{% enddocs %}

{% docs deel_public__payslip_deleted_at %}
Timestamp of when the payslip record was soft deleted in raw database
{% enddocs %}