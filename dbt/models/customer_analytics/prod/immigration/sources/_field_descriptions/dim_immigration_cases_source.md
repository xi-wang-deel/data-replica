# dim_immigration_cases_source

{% docs dim_immigration_cases_source__case_id %}
Primary key for the table and unique identifier for 1 immigration case on Deel
{% enddocs %}

{% docs dim_immigration_cases_source__organization_id %}
Unique identifier for your organization
{% enddocs %}

{% docs dim_immigration_cases_source__contract_id %}
Unique identifier for the related contract
{% enddocs %}

{% docs dim_immigration_cases_source__applicant_deel_people_id %}
Unique identifier for the applicant for this visa
{% enddocs %}

{% docs dim_immigration_cases_source__case_type %}
String field indicating which kind of immigration case
{% enddocs %}

{% docs dim_immigration_cases_source__visa_type %}
String field indicating which the type of visa related to this case
{% enddocs %}

{% docs dim_immigration_cases_source__country_name %}
The name of the country that the visa is for.
{% enddocs %}

{% docs dim_immigration_cases_source__status %}
The current status of the case on Deel
{% enddocs %}

{% docs dim_immigration_cases_source__expected_completion_date %}
The expected completion date for the case as listed on the Deel platform
{% enddocs %}

{% docs dim_immigration_cases_source__created_date %}
The date the case was created on the Deel platform
{% enddocs %}

{% docs dim_immigration_cases_source__closure_date %}
The date the case was closed on the Deel platform, if closed
{% enddocs %}

{% docs dim_immigration_cases_source__closure_reason_type %}
The categorical reason the case was closed on the Deel platform
{% enddocs %}

{% docs dim_immigration_cases_source__closure_note %}
A detailed note on why a case was closed on the Deel platform
{% enddocs %}
