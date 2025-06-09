# stg_deel_eor_experience__amendment_flows

{% docs deel_eor_experience__amendment_flows__amendment_id %}
Primary key Id of the amendment
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__x_state_template_id %}
Reference to the template used for creating the machine instance
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__eor_contract_id %}
Reference to the EOR Contract Id
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__eor_sow_id %}
Reference to EOR SOW ID. The EOR SOW model is still the source of truth for active amendments (up to date contract data)
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__machine_instance %}
XState machine instance for this amendment
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__effective_date %}
Amendment effective date - date when amendment will be effective at
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__seniority_id %}
Reference to Seniority ID - employee job seniority
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__job_title %}
Job title
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__scope %}
Job scope
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__holidays %}
Number of holidays that employee can use
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__probation_period %}
Number of probation period days - null means that probation period disabled
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__salary %}
Employee salary
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__employee_nationality %}
Employee nationality
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__start_date %}
Employee start date
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__end_date %}
Employee end date
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__work_hours_per_week %}
Amount of weekly work hours
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__sick_leave_days %}
Amount of sick leaves allowed
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__created_at %}
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__updated_at %}
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__time_off_type %}
Type of time off allowed
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__probation_period_type_for_definite %}
Type of probation period for definite contracts
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__employment_type %}
Employment type (part vs full time)
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__amendment_type %}
Amendment type. 

Values:
-LEGAL - Default
-OPS - Amendments that need to be manually prepared but do not need legal input
-INSTANT - Amendments that can be processed without employee signature
-CUSTOM - Amendments with custom document changes
-DISABLED - Amendments that are forbidden by amendment settings
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__document_type %}
Type of document
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__payroll_event_id %}
Payroll event ID referencing employment payroll events where this amendment was picked up by payroll generator
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__legal_context %}
Additional details needed for legal input
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__requested_by %}
Client ID who requested the changes
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__is_hrx_action_needed %}
Declares if ticket went through the legal flow and HRX action is needed for it to proceed
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__void_deadline %}
Date when EOR amendment will become void if not signed
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__void_deadline_type %}
Depending on when the amendment will become void - for frontend messaging purposes
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__rejection_reason %}
Reason submitted for rejection of the amendment.
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__rejection_context %}
Additional details containing rejection reason, etc.
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__active_eor_sow_id %}
Key to EOR SOW model - row which was active at the moment when amendment is created
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__is_admin %}
Flag indicating if amendment was created via Admin (vs. created by the Client)
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__source %}
Source of amendment flow creation
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__contract_change_request_id %}
Unique identifier of contract change request that the amendment flow is contained in
{% enddocs %}
