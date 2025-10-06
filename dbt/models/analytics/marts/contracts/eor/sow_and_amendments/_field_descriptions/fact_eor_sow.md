{% docs fact_eor_sow__requester_name %}
Name of the user who requested the SOW record.
{% enddocs %}

{% docs fact_eor_sow__requester_email %}
Email of the user who requested the SOW record.
{% enddocs %}

{% docs fact_eor_sow__is_legal_amendment %}
Flag (T/F) indicating if column amended_items_for_legal_review is is not null, then we can assume this is a legal amendment.
{% enddocs %}

{% docs fact_eor_sow__amendments_order %}
Order number of the SOW record - if other than 1, it means it's an amendment.
{% enddocs %}

{% docs fact_eor_sow__created_date_category %}
Date in 'yyyy-mm-dd' format if the contract was created less than 30 days ago, otherwise returns '30 days +'.
{% enddocs %}

{% docs fact_eor_sow__amendment_admin_link %}
Link to admin platform for the SOW amendment.
{% enddocs %}

{% docs fact_eor_sow__hours_since_last_sow_update %}
Number of hours since the last update of the SOW record.
{% enddocs %}

{% docs fact_eor_sow__days_since_last_sow_update %}
Number of days since the last update of the SOW record.
{% enddocs %}

{% docs fact_eor_sow__business_hours_since_last_sow_update %}
Number of business hours since the last update of the SOW record.
{% enddocs %}

{% docs fact_eor_sow__business_days_since_last_sow_update %}
Number of business days since the last update of the SOW record.
{% enddocs %}

{% docs fact_eor_sow__countersinged_at_or_now %}
Timestamp when client countersigned SOW. If not yet countersigned, this timestamp shows the current date instead.
{% enddocs %}

{% docs fact_eor_sow__is_ea_countersigned %}
T/F - Indicates if the EA amendment is countersigned.
{% enddocs %}

{% docs fact_eor_sow__time_amendment_sent_to_client_to_signed_by_client_hours %}
Number of hours between the time that the amendment was sent sent to the client and the time that the amendment was signed by the client.
{% enddocs %}

{% docs fact_eor_sow__time_amendment_sent_to_employee_to_signed_by_employee_hours %}
Number of hours between the time that the amendment was sent sent to the employee and the time that the amendment was signed by the employee.
{% enddocs %}

{% docs fact_eor_sow__total_processing_time_hours %}
Total hours taken for processing the SOW record. Time between created_at and client_signed_at.
{% enddocs %}

{% docs fact_eor_sow__deel_processing_time_hours %}
Processing time in hours, only including the amount of time in which Deel was the dependency (i.e. excluding employee and client signature times)
{% enddocs %}

{% docs fact_eor_sow__time_amendment_sent_to_client_to_signed_by_client_business_hours %}
Number of business hours between the time that the amendment was sent sent to the client and the time that the amendment was signed by the client.
{% enddocs %}

{% docs fact_eor_sow__time_amendment_sent_to_employee_to_signed_by_employee_business_hours %}
Number of business hours between the time that the amendment was sent to the employee and the time that the amendment was signed by the employee.
{% enddocs %}

{% docs fact_eor_sow__total_processing_time_business_hours %}
Total business hours taken for processing the SOW record. Time between created_at and client_signed_at.
{% enddocs %}

{% docs fact_eor_sow__deel_processing_time_business_hours %}
Processing time in business hours, only including the amount of time in which Deel was the dependency (i.e. excluding employee and client signature times)
{% enddocs %}

{% docs fact_eor_sow__effective_timezone %}
Timezone-converted timestamp of SOW effective date
{% enddocs %}

{% docs fact_eor_sow__is_amendment_pre_ea_countersignature %}
T/F - Indicates if the SOW record is an amendment created before EA countersignature.
{% enddocs %}

{% docs fact_eor_sow__is_last_amendment %}
T/F - Indicates if the SOW record is the last amendment created for the contract.
{% enddocs %}