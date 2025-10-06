# stg_deel_public__client_payroll_input_file

{% docs stg_deel_public__client_payroll_input_file__client_payroll_input_file_id %}
Primary key for the table
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__legal_entity_id %}
The legal entity this file is attached to
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__payroll_automation_external_id %}
ID of the related payroll file automation on EMS
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__payroll_event_external_id %}
ID of the related event on EMS
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__public_id %}
Unique public uuid identifier
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__uploader_id %}
ID of the uploader, references uploader_id in payroll_packages table
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__automation_result %}
Log of automation result
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__file_description %}
Description of the file
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__file_key %}
Key of the file as stored on S3
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__file_name %}
Name of the file as stored on S3
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__file_status %}
Status of the file
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__file_type %}
Type of the payroll input file based on predefined ENUM values
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__created_at %}
Timestamp of when the record was created
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__deleted_at %}
Timestamp of when the record was soft deleted
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__updated_at %}
Timestamp of when the record was last updated
{% enddocs %}