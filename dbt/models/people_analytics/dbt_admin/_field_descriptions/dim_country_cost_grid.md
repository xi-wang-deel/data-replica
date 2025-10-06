# dim_country_cost_grid

{% docs dim_country_cost_grid__department_hr %}
Name of the Deparment
{% enddocs %}

{% docs dim_country_cost_grid__estimated_employer_payroll_cost %}
Estimated annual employer cost as a percent of salary based on a country’s local taxation and compliance costs. These figures are based on available EOR cost estimations in Deel knowledge-base and will be refreshed/reviewed annually.
{% enddocs %}

{% docs dim_country_cost_grid__flc_multiplier %}
Fully Loaded Cost (FLC) multiplier rate. Used within FLC calculations for Full-Time Employee worker types only. Includes estimated employer payroll cost and additional benefits costs, where applicable. Example: Country with 22% estimated employer payroll cost and 15% benefits plan costs would have an FLC of 1.37 = 100% + (22% + 15%)
{% enddocs %}

{% docs dim_country_cost_grid__annual_benefits_plan_cost_usd %}
The annual benefits plan, in USD, that each worker on a given country costs to Deel. This value is a fixed value, not related to the workers salary or OTE.
{% enddocs %}


