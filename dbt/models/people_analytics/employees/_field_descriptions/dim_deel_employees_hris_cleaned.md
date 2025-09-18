# dim_deel_employees_hris_cleaned

{% docs dim_deel_employees_hris_cleaned__generation_bucket %}
The generation that the worker belongs depending on their year of birth
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__loaded_at %}
Timestamp of the time the table was built 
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

{% docs dim_deel_employees_hris_cleaned__has_manager_role %}
Boolean indicating if the worker has a management role.
The conditions are: 
1 - Job Level includes PM, TM or E
2 - Job title contains a comma (,), the Job Level does not include P, S, or T and the job title does not include their acquired org name
3 - The worker has direct reports
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__team %}
Description of the Team coming from the custom fields.
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__manager_route_inclusive %}
The hierarchy structure of the managers, including the own worker as the first entry
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__job_level_group %}
The group based on the job level. E.g.: (Executive, People Manager, Support)
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__has_open_investigation %}
Indicates if the worker has an open investigation regarding Policy Violation or Workplace conflict
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__is_currently_on_pip %}
Indicates if the worker is currently on PIP (Performance Improvement Plan)
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__had_pip_in_last_6_months %}
Indicates if the worker was on PIP in the last 6 months
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__has_received_1_or_2 %}
Indicates if the worker has received scores 1 or 2 in the last 2 PMCs
{% enddocs %}

{% docs dim_deel_employees_hris_cleaned__is_eligible_mobility %}
Indicates if the worker is eligible for mobility
{% enddocs %}
