# fact_gp_payroll_cycles.sql

{% docs fact_gp_payroll_cycles__payroll_submission_status %}
The payroll submission status, comparing the first payroll submission date and the expected submission date. First payroll submission date is the first date the client submitted the payroll report
{% enddocs %}

{% docs fact_gp_payroll_cycles__payroll_publishing_status %}
The payroll publishing status, comparing the first payroll published date and the expected published date. First payroll published date is the first date the PRM published the payroll package on GP Cycle View
{% enddocs %}

{% docs fact_gp_payroll_cycles__payroll_approval_status %}
The payroll approval status, comparing the first payroll approved date and the expected approval date. First payroll approved date is the first date the client approved the payroll event
{% enddocs %}

{% docs fact_gp_payroll_cycles__payslip_publishing_status %}
The payslip publishing status, comparing the first payroll`s payslip published date and the expected payslip publishing date. Payslip published date is the date when a GPPayslip is published and this field consider the first payslip published date for each payroll 
{% enddocs %}

# dim_gp_client_input_files

{% docs dim_gp_client_input_files__client_payroll_input_file_id %}
"Primary key for the table"
{% enddocs %}

{% docs dim_gp_client_input_files__legal_entity_id %}
"The legal entity this file is attached to"
{% enddocs %}

{% docs dim_gp_client_input_files__payroll_automation_external_id %}
"ID of the related payroll file automation on EMS"
{% enddocs %}

{% docs dim_gp_client_input_files__payroll_event_external_id %}
"ID of the related event on EMS"
{% enddocs %}

{% docs dim_gp_client_input_files__public_id %}
"Unique public uuid identifier"
{% enddocs %}

{% docs dim_gp_client_input_files__uploader_id %}
"ID of the uploader, references uploader_id in payroll_packages table"
{% enddocs %}

{% docs dim_gp_client_input_files__automation_result %}
"Log of automation result"
{% enddocs %}

{% docs dim_gp_client_input_files__file_description %}
"Description of the file"
{% enddocs %}

{% docs dim_gp_client_input_files__file_name %}
"Name of the file as stored on S3"
{% enddocs %}

{% docs dim_gp_client_input_files__file_status %}
"Status of the file"
{% enddocs %}

{% docs dim_gp_client_input_files__file_type %}
"Type of the payroll input file based on predefined ENUM values"
{% enddocs %}

{% docs dim_gp_client_input_files__created_at %}
"Timestamp of when the record was created"
{% enddocs %}

{% docs dim_gp_client_input_files__deleted_at %}
"Timestamp of when the record was soft deleted"
{% enddocs %}

{% docs dim_gp_client_input_files__updated_at %}
"Timestamp of when the record was last updated"
{% enddocs %}