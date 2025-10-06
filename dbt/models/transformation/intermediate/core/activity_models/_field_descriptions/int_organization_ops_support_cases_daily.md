# int_organization_ops_support_cases_daily


{% docs int_organization_ops_support_cases_daily__unique_key %}
Unique id for a record. A surrogate key created from date, organization, and business unit, and primary product code.
{% enddocs %}

{% docs int_organization_ops_support_cases_daily__reporting_date %}
The date when the support case was created. Used for daily aggregation of cases.
{% enddocs %}

{% docs int_organization_ops_support_cases_daily__organization_id %}
Unique identifier of the organization associated with the support case.
{% enddocs %}

{% docs int_organization_ops_support_cases_daily__business_unit %}
The internal business unit responsible for or associated with the organization.
{% enddocs %}

{% docs int_organization_ops_support_cases_daily__primary_product_code %}
Primary product code linked to the organization at the time of the support case.
{% enddocs %}

{% docs int_organization_ops_support_cases_daily__total_ops_support_cases_created %}
Total number of distinct support cases (based on `root_ticket_id`) created for the organization on the reporting date.
{% enddocs %}

{% docs int_organization_ops_support_cases_daily__total_ops_support_cases_created_payroll %}
Total number of support cases created for the Payroll group category for the organization on the reporting date.
{% enddocs %}