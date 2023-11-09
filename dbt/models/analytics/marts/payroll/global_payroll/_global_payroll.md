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

# dim_gp_general_ledger

{% docs dim_gp_general_ledger__gp_gl_template_id %}
"The template ID used in the GP General Ledger report"
{% enddocs %}

{% docs dim_gp_general_ledger__payroll_legal_entity_id %}
"The payroll entity ID for each GP General Ledger report"
{% enddocs %}

{% docs dim_gp_general_ledger__payroll_package_external_id %}
"The payroll package ID for the GP General Ledger report. FK to connect to the PK of the payroll package models"
{% enddocs %}

{% docs dim_gp_general_ledger__category %}
"Category of the report template, one of enum GlobalLedgerReportCategory"
{% enddocs %}

{% docs dim_gp_general_ledger__consolidation_type %}
"Consolidation type of the report template, one of enum GlobalLedgerReportConsolidationType"
{% enddocs %}

{% docs dim_gp_general_ledger__file_generation_format %}
"File generation format of the report template, one of enum GlobalLedgerFileGenerationFormat"
{% enddocs %}

{% docs dim_gp_general_ledger__gp_gl_template_name %}
"Name of the report template, defined by the user"
{% enddocs %}

{% docs dim_gp_general_ledger__posting_date_type %}
"Posting date of the report template, one of enum GlobalLedgerPostingDate"
{% enddocs %}

{% docs dim_gp_general_ledger__report_created_at %}
Global Ledger report creation timestamp
{% enddocs %}

{% docs dim_gp_general_ledger__report_updated_at %}
Timestamp of the last update of the GP General Ledger record
{% enddocs %}

{% docs dim_gp_general_ledger__template_created_at %}
Timestamp of the moment when the GL template was created
{% enddocs %}

{% docs dim_gp_general_ledger__template_deleted_at %}
Timestamp of the moment when the GL template was deleted
{% enddocs %}

{% docs dim_gp_general_ledger__template_updated_at %}
Timestamp of the moment when the GL template was last updated
{% enddocs %}