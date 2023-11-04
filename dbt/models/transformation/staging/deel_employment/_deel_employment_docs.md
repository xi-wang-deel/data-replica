# stg_deel_employment__payroll_calendar

{% docs deel_employment_payroll_calendar__updated_at %}
The timestamp of when the calendar was lastly updated, when the client reuploads their calendar
{% enddocs %}

{% docs deel_employment_payroll_calendar__payroll_submission_date %}
Deadline for client to submit client payroll report
{% enddocs %}

{% docs deel_employment_payroll_calendar__payroll_processing_date %}
Deadline for PRM to publish payroll package
{% enddocs %}

{% docs deel_employment_payroll_calendar__payroll_approval_date %}
Deadline for client to approve payroll package
{% enddocs %}

{% docs deel_employment_payroll_calendar__payroll_funding_date %}
Deadline for client to fund Deel
{% enddocs %}

{% docs deel_employment_payroll_calendar__payment_receipt_date %}
Deadline for receipt of client funds
{% enddocs %}

{% docs deel_employment_payroll_calendar__payslips_published_date %}
Deadline for PRM to publish employee payslips
{% enddocs %}

# stg_deel_employment__payroll_settings

{% docs deel_employment_payroll_settings__is_soft_gp_enabled %}
Indicates that an entity payroll is processed by a third party
{% enddocs %}

# stg_deel_employment__employees

{% docs deel_employment_employees__employee_id %}
Primary key
{% enddocs %}

{% docs deel_employment_employees__profile_id %}
Optional external ID for the Deel profile associated with the employee
{% enddocs %}

{% docs deel_employment_employees__first_name %}
Employee first name
{% enddocs %}

{% docs deel_employment_employees__last_name %}
Employee last name
{% enddocs %}

{% docs deel_employment_employees__middle_name %}
Employee middle name
{% enddocs %}

{% docs deel_employment_employees__preferred_name %}
Employee preferred name
{% enddocs %}

{% docs deel_employment_employees__nationality %}
The nationality of the employee
{% enddocs %}

{% docs deel_employment_employees__mobile_phone %}
Employee mobile phone number
{% enddocs %}

{% docs deel_employment_employees__home_phone %}
Employee home phone number
{% enddocs %}

# stg_deel_employment__global_ledger_reports

{% docs stg_deel_employment__global_ledger_reports__global_general_ledger_report_id %}
Table PK. Identify the GP General Ledger report
{% enddocs %}

{% docs stg_deel_employment__global_ledger_reports__global_general_ledger_report_template_id %}
The template ID used in the GP General Ledger report
{% enddocs %}

{% docs stg_deel_employment__global_ledger_reports__payroll_legal_entity_id %}
The payroll entity ID for each GP General Ledger report
{% enddocs %}

{% docs stg_deel_employment__global_ledger_reports__payroll_package_external_id %}
The payroll package ID for the GP General Ledger report. FK to connect to the PK of the payroll package models
{% enddocs %}

{% docs stg_deel_employment__global_ledger_reports__created_at %}
Global Ledger report creation timestamp 
{% enddocs %}

{% docs stg_deel_employment__global_ledger_reports__updated_at %}
Timestamp of the last update of the GP General Ledger record
{% enddocs %}