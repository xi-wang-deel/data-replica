# deel_mobility_retention.sql

{% docs contract_first_month %}
Month the contract has its first SaaS revenue, it marks the initiation of a cohort
{% enddocs %}

{% docs analysed_month %}
Month in which the churn is assessed
{% enddocs %}

{% docs is_mobility %}
Classifier to check if a contract has ever had any mobility product team revenue
{% enddocs %}

{% docs number_contracts %}
How many contracts were created in that first_contract_month
{% enddocs %}

{% docs number_months %}
Number months between the contract first month and the analysed month
{% enddocs %}

{% docs number_active_contracts %}
How many contracts are still active at the end of the analysed month
{% enddocs %}

{% docs active_percentage %}
Out of all the contracts that were created in that contract_created_month, how many are still active in this analysed month
{% enddocs %}

# deel_mobility_visa_types.sql

{% docs requirement_id %}
Id of the visa type requirement
{% enddocs %}

{% docs name %}
name of the record
{% enddocs %}

{% docs country %}
country code of the record
{% enddocs %}

{% docs deel_mobility_region %}
mobility region for the country
{% enddocs %}

{% docs fee_currency %}
Visa requirements and fees: fee currency
{% enddocs %}

{% docs fee %}
Amount charged for the visa type
{% enddocs %}

{% docs support_type %}
Array with the types of support this visa type offers
{% enddocs %}

{% docs visa_requirements %}
Requirements for the visa to be given to someone, deprecated column after country manager was released
{% enddocs %}

{% docs salary_currency %}
currency of the salary the visa will be in
{% enddocs %}

{% docs salary_minimum %}
Minimum salary permitted by the visa
{% enddocs %}

{% docs minimum_timeline %}
minimum time it takes to process a visa
{% enddocs %}

{% docs maximum_timeline %}
maximum time it takes to process a visa
{% enddocs %}

{% docs is_sponsored_by_deel %}
is the visa sponsored by deel
{% enddocs %}

{% docs created_at %}
timestamp of the record creation
{% enddocs %}

{% docs updated_at %}
timestamp of the last record update
{% enddocs %}

{% docs salary_required %}
minimum salary for the visa
{% enddocs %}

{% docs age_required %}
minimum age for the visa
{% enddocs %}

{% docs experience_required %}
time of experience required for the visa
{% enddocs %}

{% docs education_level_required %}
education level required for the visa
{% enddocs %}

{% docs salary_currency_required %}
salary currency required for the visa
{% enddocs %}

{% docs employment_duration_required %}
employment duration required for the visa
{% enddocs %}

# deel_mobility_application_stage_duration

{% docs deel_mobility_application_stage_duration__id %}
"Visa immigration assessment id"
{% enddocs %}

{% docs deel_mobility_application_stage_duration__hours_to_process %}
"A field which represents the duration in hours that it takes to process a particular stage of the mobility application"
{% enddocs %}

{% docs deel_mobility_application_stage_duration__is_last_stage %}
"A boolean which indicates whether the stage in question is the final stage of the mobility application process"
{% enddocs %}

{% docs deel_mobility_application_stage_duration__status %}
"Visa immigration assessment status"
{% enddocs %}

{% docs deel_mobility_application_stage_duration__unique_key %}
"Unique key for each row in model, a surrogate key of va id and contract id"
{% enddocs %}