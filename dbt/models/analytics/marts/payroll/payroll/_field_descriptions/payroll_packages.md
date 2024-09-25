# payroll_packages

{% docs payroll_packages__gp_gl_template_id %}
"The template ID used in the GP General Ledger report"
{% enddocs %}

{% docs payroll_packages__icp_id %}
"FK for ICP database"
{% enddocs %}

{% docs payroll_packages__legal_entity_id %}
"Payroll package entity ID"
{% enddocs %}

{% docs payroll_packages__payroll_event_external_id %}
"Payroll package event ID"
{% enddocs %}

{% docs payroll_packages__payroll_package_id %}
"The package ID"
{% enddocs %}

{% docs payroll_packages__payroll_settings_id %}
"The payroll settings ID"
{% enddocs %}

{% docs payroll_packages__uploader_id %}
"Payroll package uploaded ID"
{% enddocs %}

{% docs payroll_packages__country %}
""
{% enddocs %}

{% docs payroll_packages__cycle_type %}
"The frequency with which payroll occurs. It could be WEEKLY, BIWEEKLY, MONTHLY, BIMONTHLY, etc"
{% enddocs %}

{% docs payroll_packages__experience_type %}
"Identifies the type of experience (GP or EOR) these settings refer to"
{% enddocs %}

{% docs payroll_packages__has_embedded_payroll_enabled %}
"Boolean flag to identify if the payroll setting has embedded payroll enabled. Embedded payroll is an internal term for US Payroll. More information: https://wiki.deel.network/en/internal/pkb/Embedded-payroll/us-embedded-payroll"
{% enddocs %}

{% docs payroll_packages__is_correction %}
""
{% enddocs %}

{% docs payroll_packages__is_payroll_entity_setting_active %}
"Indicates is payroll settings active or not"
{% enddocs %}

{% docs payroll_packages__is_soft_gp_enabled %}
"Indicates that an entity payroll is processed by a third party"
{% enddocs %}

{% docs payroll_packages__number_of_employees %}
"Number of employees in the payroll package type payslips and global payslips packages"
{% enddocs %}

{% docs payroll_packages__number_of_payslips %}
"Number of payslips in the payroll package type payslips and global payslips packages"
{% enddocs %}

{% docs payroll_packages__package_type %}
"Payroll package type"
{% enddocs %}

{% docs payroll_packages__payroll_event_external_reference %}
"Payroll cycle reference from the payroll package in the form of payroll type (weekly, monthly, offycle, etc) and payroll cycle date"
{% enddocs %}

{% docs payroll_packages__payroll_event_external_type %}
"Payroll type (weekly, monthly, offycle, etc)"
{% enddocs %}

{% docs payroll_packages__upload_status %}
"Payroll package upload status"
{% enddocs %}

{% docs payroll_packages__created_at %}
"Timestamp to identify when the payroll settings was created"
{% enddocs %}

{% docs payroll_packages__deleted_at %}
"Timestamp of when the payroll package was deleted"
{% enddocs %}

{% docs payroll_packages__first_payroll_approved_at %}
"First date the client approved the payroll event"
{% enddocs %}

{% docs payroll_packages__first_payroll_prm_uploaded_at %}
"First date the PRM uploaded G2N and Payslips files. For offcyles and parallel events the payslips file is not mandatory"
{% enddocs %}

{% docs payroll_packages__first_payroll_published_at %}
"First date the PRM published the payroll package on GP Cycle View"
{% enddocs %}

{% docs payroll_packages__first_payroll_submitted_at %}
"First date the client submitted the payroll report"
{% enddocs %}

{% docs payroll_packages__published_at %}
"Timestamp of when the payroll package was published"
{% enddocs %}

{% docs payroll_packages__updated_at %}
"Timestamp to identify when the payroll settings was last updated"
{% enddocs %}

{% docs payroll_packages__uploaded_at %}
"Timestamp of when the payroll package was uploaded"
{% enddocs %}

{% docs payroll_packages__work_cycle_end_date %}
"Work cycle end date"
{% enddocs %}

{% docs payroll_packages__work_cycle_start_date %}
"Work cycle end date"
{% enddocs %}

{% docs payroll_packages__customer_deliverable_id %}
FK for customer deliverable table.
{% enddocs %}

{% docs payroll_packages__description %}
Payroll package description created by PRMs
{% enddocs %}

{% docs payroll_packages__uploader_email %}
Payroll package uploader deel email 
{% enddocs %}

{% docs payroll_packages__is_uploader_prm %}
TRUE if the uploader of the payroll package is a PRM (present in the dim_country_assignments or have +prm in email)
{% enddocs %}

{% docs payroll_packages__uploader_job_title %}
it is the job title of the payroll package uploader
{% enddocs %}
