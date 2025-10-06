# int_organization_ops_support_cases_monthly


{% docs int_organization_ops_support_cases_monthly__unique_key %}
Unique id for a record. A surrogate key created from reporting month, organization, business unit, and primary product code.
{% enddocs %}

{% docs int_organization_ops_support_cases_monthly__reporting_month %}
The month when the support cases were created. Used for monthly aggregation of cases.
{% enddocs %}

{% docs int_organization_ops_support_cases_monthly__organization_id %}
Unique identifier of the organization associated with the support cases.
{% enddocs %}

{% docs int_organization_ops_support_cases_monthly__business_unit %}
The internal business unit responsible for or associated with the organization.
{% enddocs %}

{% docs int_organization_ops_support_cases_monthly__primary_product_code %}
Primary product code linked to the organization during the reporting month.
{% enddocs %}

{% docs int_organization_ops_support_cases_monthly__total_ops_support_cases_created %}
Total number of distinct support cases (based on `root_ticket_id`) created for the organization during the reporting month.
{% enddocs %}

{% docs int_organization_ops_support_cases_monthly__total_ops_support_cases_created_payroll %}
Total number of support cases created under the Payroll group category for the organization during the reporting month.
{% enddocs %}

{% docs int_organization_ops_support_cases_monthly__is_top_1000_total_cases %}
Boolean flag indicating whether the organization is among the top 1000 by total number of support cases created in the reporting month.
{% enddocs %}

{% docs int_organization_ops_support_cases_monthly__is_top_1000_payroll_cases %}
Boolean flag indicating whether the organization is among the top 1000 by Payroll-related support cases created in the reporting month.
{% enddocs %}