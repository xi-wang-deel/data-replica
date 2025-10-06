
# rpt_payslip_quality

{% docs rpt_payslip_quality__contract_oid %}
Foreign key for multiple models. It is the contract OID
{% enddocs %}

{% docs rpt_payslip_quality__employee_profile_id %}
FK to profile table for employee
{% enddocs %}

{% docs rpt_payslip_quality__payroll_event_id %}
Identify the payroll event (cycle)
{% enddocs %}

{% docs rpt_payslip_quality__payroll_package_id %}
FK to payroll package table
{% enddocs %}

{% docs rpt_payslip_quality__payslip_id %}
PK showing the unique id of each row
{% enddocs %}

{% docs rpt_payslip_quality__rejected_by_user_id %}
ID of the user who rejected payslips
{% enddocs %}

{% docs rpt_payslip_quality__uploader_user_id %}
ID of the user who uploaded payslips
{% enddocs %}

{% docs rpt_payslip_quality__adjusted_after_published %}
Boolean field indicates if the payslip is adjusted after published
{% enddocs %}

{% docs rpt_payslip_quality__count_flag %}
Count of how many QA flags for that payslip
{% enddocs %}

{% docs rpt_payslip_quality__cycle_quality %}
Cycle quality from payroll cycle quality framework
{% enddocs %}

{% docs rpt_payslip_quality__datediff_upload_payslip %}
datediff from uploaded payslip to upload payslip due date
{% enddocs %}

{% docs rpt_payslip_quality__flag_description %}
The description of the created QA flag
{% enddocs %}

{% docs rpt_payslip_quality__has_qa_flag %}
Boolean field indicates whether this payslip has any qa flag
{% enddocs %}

{% docs rpt_payslip_quality__is_deleted %}
Boolean field indicates whether this payslip is deleted
{% enddocs %}

{% docs rpt_payslip_quality__payment_status %}
Payment status of the payslip
{% enddocs %}

{% docs rpt_payslip_quality__payroll_event_type %}
The type of the event referenced by payroll_event_external_id
{% enddocs %}

{% docs rpt_payslip_quality__payslip_publishing_status %}
The publishing status of the payslip
{% enddocs %}

{% docs rpt_payslip_quality__contract_type_main %}
The payslip contract type. Could be EOR, GP, PEO or HRIS
{% enddocs %}

{% docs rpt_payslip_quality__publisher_user_id %}
ID of the user who published payslips
{% enddocs %}

{% docs rpt_payslip_quality__publisher_user_email %}
The email of the user who published the payslips
{% enddocs %}

{% docs rpt_payslip_quality__rejected_reason %}
The reason for rejecting payslip
{% enddocs %}

{% docs rpt_payslip_quality__payslip_status %}
Payslip status
{% enddocs %}

{% docs rpt_payslip_quality__upload_status %}
Payslip upload status
{% enddocs %}

{% docs rpt_payslip_quality__was_payslip_perfect %}
Boolean field indicates whether the payslip was perfect
{% enddocs %}

{% docs rpt_payslip_quality__cycle_end_date %}
Payroll cycle end date
{% enddocs %}

{% docs rpt_payslip_quality__cycle_start_date %}
Payroll cycle start date
{% enddocs %}

{% docs rpt_payslip_quality__payslip_deleted_at %}
Timestamp of when the payroll package was deleted
{% enddocs %}

{% docs rpt_payslip_quality__expected_pay_date %}
Payroll cycle expected pay date
{% enddocs %}

{% docs rpt_payslip_quality__paid_at %}
Timestamp when the payslip's payment request is completed
{% enddocs %}

{% docs rpt_payslip_quality__payslip_published_at %}
Date of publication of payslip. When null comes directly from the database, the updated date is taken into account when the status is published
{% enddocs %}

{% docs rpt_payslip_quality__upload_due_at %}
Payslip upload due date
{% enddocs %}

{% docs rpt_payslip_quality__payslip_uploaded_at %}
Payslip uploaded date. It is usually the same value as the created_at field
{% enddocs %}
