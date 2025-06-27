# dim_deel_employees_hris_cleaned

{% docs dim_deel_employees_hris_cleaned__generation_bucket %}
The generation that the worker belongs depending on their year of birth
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__loaded_at %}
Timestamp of the time the table was built 
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__estimated_usd_base_annual_compensation %}
An estimated conversion of the workers annual base pay in their local currency to USD. The conversion is done getting the latest available conversion rate
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__target_commission_amount_estimated_usd %}
An estimated conversion of the workers commission in their local currency to USD. The conversion is done getting the latest available conversion rate
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__target_bonus_annual_amount_estimated_usd %}
An estimated conversion of the workers bonus in their local currency to USD. The conversion is done getting the latest available conversion rate
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__annual_worker_cost_usd_estimated %}
The worker cost is calculated through the OTE (in USD) * flc multiplier (depending on the contract type and country) + annual_benefits_plan_cost_usd (depending on the contract type and country)
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__monthly_worker_cost_usd_estimated %}
The annual worker cost usd estimated divided by 12 months
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__job_profile %}
A standardized classification that defines the responsibilities, required skills, and role expectations for a job, distinct from the job title.
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__country_tier %}
The tier of a country. It goes from 1 to 4, where 1 is the highest tier and 4 is the lowest.
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__tax_doc_name %}
The name of the document used for tax purposes
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__tax_doc_number %}
The number of the document in the tax doc name field
{% enddocs %}


{% docs dim_deel_employees_hris_cleaned__days_in_current_role %}
How many days the worker is in the current role
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__months_in_current_role %}
How many months the worker is in the current role
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__years_in_current_role %}
How many years the worker is in the current role
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__time_in_role_bucket %}
The category of the time in role
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__division %}
Org structure which will be used to map General Manager Business Units. This will be used to map workers who fall outside of direct orgs/reporting lines but support GM-led initiatives
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__has_manager_role %}
Boolean indicating if the worker has a management role.
The conditions are: 
1 - Job Level includes PM, TM or E
2 - Job title contains a comma (,), the Job Level does not include P, S, or T and the job title does not include their acquired org name
3 - The worker has direct reports
{% enddocs %}
