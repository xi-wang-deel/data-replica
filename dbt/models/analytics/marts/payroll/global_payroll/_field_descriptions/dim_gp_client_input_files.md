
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
