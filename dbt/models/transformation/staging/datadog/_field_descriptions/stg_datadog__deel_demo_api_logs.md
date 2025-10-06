# stg_datadog__deel_demo_api_logs

{% docs stg_datadog__deel_demo_api_logs__request_id %}
ID for for each log event request.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__log_level %}
Log level (e.g., info, error).
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__log_message %}
Detailed log message describing the event.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__demo_email %}
Email of the generated demo account.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__user_email %}
Email of the user creating the demo account.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__client_first_name %}
First name of the client associated with the demo account.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__client_last_name %}
Last name of the client associated with the demo account.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__organization_name %}
Organization name linked to the demo account.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__is_analytics_enabled %}
Boolean flag indicating if analytics is enabled for the demo account.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__is_deel_it_enabled %}
Boolean flag indicating if Deel IT is enabled.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__is_vms_enabled %}
Boolean flag indicating if Vendor Management System (VMS) is enabled.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__account_type %}
Indicates whether the demo account was system-generated or user-generated.

- **System-generated**: Pre-created accounts with default settings, retrievable by users.  
- **User-generated**: Created from scratch for custom configurations.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__is_account_generated %}
Boolean flag indicating if the demo account was successfully created.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__account_creation_duration_in_minutes %}
Time taken (in minutes) to complete the demo account creation.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__is_error %}
Boolean flag indicating if error occured during demo account creation.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__log_saved_at %}
Timestamp when the log entry was saved.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__started_at %}
Timestamp when the demo account creation started.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__completed_at %}
Timestamp when the demo account creation was successfully completed.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__log_record %}
Raw JSON log entry containing full details of the log event.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__gp_countries %}
List of countries where Global Payroll is enabled.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__gp_pay_through_deel_countries %}
List of countries where Global Payroll payments go through Deel.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__is_plugins_enabled %}
Indicates whether the Deel Plugins was enabled for the demo account.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__is_deel_engage_enabled %}
Indicates whether the Deel Engage product was enabled for the demo account.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__is_compensation_management_enabled %}
Indicates whether Compensation Management was enabled for the demo account.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__is_global_payroll_enabled %}
Indicates whether Global Payroll was enabled for the demo account.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__is_payroll_connect_enabled %}
Indicates whether Payroll Connect was enabled for the demo account.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__is_hris_enabled %}
Indicates whether the HRIS product was enabled for the demo account.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__is_peo_enabled %}
Indicates whether the PEO product was enabled for the demo account.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__is_mobility_enabled %}
Indicates whether the Mobility feature was enabled for the demo account.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__is_workflow_automation_enabled %}
Indicates whether Workflow Automation was enabled for the demo account.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__is_prevent_account_deletion_enabled %}
Indicates whether the "prevent account deletion" option was enabled for the demo account.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__is_global_payroll_customized %}
True if Global Payroll settings were customized.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__is_contractor_settings_customized %}
True if custom contractor settings were customized.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__is_eor_settings_customized %}
True if EOR contracts settings were customized.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__salesforce_opportunity_id %}
Salesforce Opportunity ID associated with the event, created for product showcase customer calls.
{% enddocs %}

{% docs stg_datadog__deel_demo_api_logs__salesforce_usage_type %}
Type of usage selected. Can be `general_usage`, `internal_practice` or `product_showcase_customer_call`.
{% enddocs %}