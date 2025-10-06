# stg_deel_integrations__events

{% docs stg_deel_integrations__events__event_id %}
The unique ID for the integration event. The event can be related to integration sync or plugin, currently only for syncs.
{% enddocs %}

{% docs stg_deel_integrations__events__integration_id %}
The ID of the integration.
{% enddocs %}

{% docs stg_deel_integrations__events__resource_id %}
The ID of resource that is synced against the integration.
{% enddocs %}

{% docs stg_deel_integrations__events__raw_external_employee_id %}
The raw employee reference ID for the sync.
{% enddocs %}

{% docs stg_deel_integrations__events__external_employee_id %}
The external employee ID for the sync.
Created as a surrogate key using integration_id and employee_reference_id from the source data.
{% enddocs %}

{% docs stg_deel_integrations__events__legal_entity_id %}
Legal entity ID associated with the sync.
{% enddocs %}

{% docs stg_deel_integrations__events__event_type %}
The type of the event.
{% enddocs %}

{% docs stg_deel_integrations__events__event_status %}
The status of the event.
{% enddocs %}

{% docs stg_deel_integrations__events__event_category %}
The category of the event, can be `sync` or `integration_status_change`.
{% enddocs %}

{% docs stg_deel_integrations__events__accounting_plugin %}
The accounting integration plugin associated with the sync.
{% enddocs %}

{% docs stg_deel_integrations__events__error_message %}
The error message if the sync results in an error.
{% enddocs %}

{% docs stg_deel_integrations__events__is_synced %}
True if the sync is successful.
{% enddocs %}

{% docs stg_deel_integrations__events__is_error %}
True if the sync is error.
{% enddocs %}

{% docs stg_deel_integrations__events__is_gp_resource %}
True if sync is associated with GP (global payroll).
{% enddocs %}

{% docs stg_deel_integrations__events__is_invoice %}
True if sync is associated with invoice.
{% enddocs %}

{% docs stg_deel_integrations__events__is_gl %}
True if sync is associated with GL (General Ledger).  
General Ledger is a complete record of all the financial transactions of a business, organized by accounts. Deel allows clients to set up a GL from an approved payroll.
{% enddocs %}

{% docs stg_deel_integrations__events__error_type %}
Type of error, categorizing error messages based on their content.  

**Error Types:**
- **accounting error:** issues related to financial transactions or records.
- **approval limit error:** errors caused by exceeding limits set for approval processes.
- **archived data error:** errors occurring due to attempts to access or modify archived information.
- **data read error:** errors encountered when reading or accessing data.
- **data validation error:** errors resulting from invalid or missing data entries or formats.
- **employee data error:** errors related to issues with employee information or records.
- **file attachment error:** errors occurring when handling or attaching files.
- **file import error:** errors encountered while importing files or data.
- **file not found error:** errors indicating inability to locate specified files.
- **invalid reference error:** errors due to references or identifiers that are incorrect or not recognized.
- **payment configuration error:** errors related to configuration issues with payment methods or settings.
- **payroll configuration error:** errors related to configuration issues with payroll processes or settings.
- **permission error:** errors indicating insufficient permissions to perform an action.
- **request error:** errors occurring during the processing or handling of requests.
- **subscription error:** errors related to subscription or service plan issues.
- **timeout error:** errors due to operations taking longer than allowed time limits.
- **user input error:** errors resulting from incorrect or incomplete user inputs.
- **vendor creation error:** errors occurring during the creation or setup of vendors.
- **other:** errors that do not fit into any specific predefined category.
{% enddocs %}

{% docs stg_deel_integrations__events__error_category %}
Categorizes errors for GP and accounting errors as follows:
- `client preventable error`: errors caused by incomplete or incorrect client-provided data or configurations.
- `product preventable error`: system-related errors, fixable through product enhancements.
- `undefined error`: ambiguous errors.
- `uncategorized`: unclassified errors.
{% enddocs %}

{% docs stg_deel_integrations__events__has_solution %}
Flags if the sync error has a suggested solution.
{% enddocs %}

{% docs stg_deel_integrations__events__onboarding_status %}
Onboarding status of the integration. `in_qa` indicates it's in initial setup by an integration specialist.
{% enddocs %}

{% docs stg_deel_integrations__events__contract_id %}
ID of the contract associated with `gp_employee` sync.
{% enddocs %}
