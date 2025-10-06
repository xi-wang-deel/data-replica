
# stg_deel_employment__payout_packages

{% docs stg_deel_employment__payout_packages__legal_entity_id %}
ID of entity. FK for entity models
{% enddocs %}

{% docs stg_deel_employment__payout_packages__payout_package_id %}
Primary key
{% enddocs %}

{% docs stg_deel_employment__payout_packages__payroll_event_id %}
ID of payroll cycle. FK for payroll event models
{% enddocs %}

{% docs stg_deel_employment__payout_packages__s3_file_id %}
""
{% enddocs %}

{% docs stg_deel_employment__payout_packages__amount %}
Payout package amount compound by sum of all request amount in the package in local currency
{% enddocs %}

{% docs stg_deel_employment__payout_packages__country %}
Country of contract ID
{% enddocs %}

{% docs stg_deel_employment__payout_packages__creation_reasons %}
The reasons why the manual payout package was created
{% enddocs %}

{% docs stg_deel_employment__payout_packages__creation_reasons_description %}
The description of reasons why the manual payout package was created
{% enddocs %}

{% docs stg_deel_employment__payout_packages__currency %}
Currency of the payout package
{% enddocs %}

{% docs stg_deel_employment__payout_packages__has_been_updated %}
Boolean indicates whether the payout package was modified after submission
{% enddocs %}

{% docs stg_deel_employment__payout_packages__informational_status %}
Define if the package containing requests that are paid by client or by deel, for filter by CFMs
{% enddocs %}

{% docs stg_deel_employment__payout_packages__is_automated_flow %}
Boolean indicates whether the payout package was created using automated flow
{% enddocs %}

{% docs stg_deel_employment__payout_packages__is_completed %}
""
{% enddocs %}

{% docs stg_deel_employment__payout_packages__is_concerned_by_fx_contracts %}
TRUE if the payout package contains EOR contracts in a different currency from the local currency (FX contracts)
{% enddocs %}

{% docs stg_deel_employment__payout_packages__is_manual_payout_package %}
TRUE if the payout package was created and processed manually, rather than through an automated system
{% enddocs %}

{% docs stg_deel_employment__payout_packages__is_ocp %}
Custom boolean field. True if name has "OCP" substring
{% enddocs %}

{% docs stg_deel_employment__payout_packages__legal_entity_name %}
Entity name
{% enddocs %}

{% docs stg_deel_employment__payout_packages__name %}
Payout package name
{% enddocs %}

{% docs stg_deel_employment__payout_packages__number_of_payout_requests %}
Number of payout request in the payout package
{% enddocs %}

{% docs stg_deel_employment__payout_packages__original_file_s3_key %}
""
{% enddocs %}

{% docs stg_deel_employment__payout_packages__payer_type %}
Payer type for net salaries payout packages
{% enddocs %}

{% docs stg_deel_employment__payout_packages__payout_type %}
Payout package type. It could be SALARY of LIABILITIES for payroll cycles
{% enddocs %}

{% docs stg_deel_employment__payout_packages__status %}
Status of the payout package
{% enddocs %}

{% docs stg_deel_employment__payout_packages__created_at %}
When payout package is created
{% enddocs %}

{% docs stg_deel_employment__payout_packages__deleted_at %}
When payout package is deleted
{% enddocs %}

{% docs stg_deel_employment__payout_packages__due_date %}
Payout package payment due date
{% enddocs %}

{% docs stg_deel_employment__payout_packages__updated_at %}
When payout package is updated lastly
{% enddocs %}