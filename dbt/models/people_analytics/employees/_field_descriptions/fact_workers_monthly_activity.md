# fact_workers_monthly_activity

{% docs fact_workers_monthly_activity__unique_key %}
The unique key of the model. It's comprised by the following fields: base_month, legal_entity_name, contract_type_main, contract_country_code, nationality, is_manager, department_top_level, business_control, parent_department, department, department_tier_2, department_tier_3, department_tier_4, department_tier_5, department_tier_6, acquired_org
{% enddocs %}

{% docs fact_workers_monthly_activity__base_month %}
The month being evaluated
{% enddocs %}

{% docs fact_workers_monthly_activity__ops_department %}
The ops department - created using various department tiers.
{% enddocs %}

{% docs fact_workers_monthly_activity__simplified_job_title %}
Cleaned job title. This means that seniority, country/region specifics and any difference in capitalisation etc has been cleaned.
{% enddocs %}

{% docs fact_workers_monthly_activity__total_monthly_compensation_estimated_usd %}
The estimated total compensation, in USD, of a given month
{% enddocs %}

{% docs fact_workers_monthly_activity__total_on_target_bonus_monthly_usd %}
The total on target bonus amount, in USD, of a given month
{% enddocs %}

{% docs fact_workers_monthly_activity__total_on_target_commission_monthly_usd %}
The total on target commission amount, in USD, of a given month
{% enddocs %}

{% docs fact_workers_monthly_activity__total_ote_usd %}
The total OTE (On Target Earnings), in USD, of a given month
{% enddocs %}

{% docs fact_workers_monthly_activity__total_benefits_plan_cost_usd %}
The total benefits plan costs, in USD, of a given a month. The total benefit costs is related to the worker's country, and it is a fixed amount, not proportional to their salary
{% enddocs %}

{% docs fact_workers_monthly_activity__total_worker_cost_usd_estimated %}
The total estimated worker cost, in USD, of a given month. The Worker Cost is the sum of OTE * FLC (fully loaded cost) multiplier + benefits plan cost 
{% enddocs %}

{% docs fact_workers_monthly_activity__total_active_workers %}
The total of workers that were active on the first day of a given month
{% enddocs %}

{% docs fact_workers_monthly_activity__total_hired_workers %}
The total of workers that were hired throughout a given month
{% enddocs %}

{% docs fact_workers_monthly_activity__total_terminated_workers %}
The total of workers that were terminated throughout a given month
{% enddocs %}

{% docs fact_workers_monthly_activity__total_whole_month_workers %}
The total of workers that were active throught the first and last day of a given month
{% enddocs %}

{% docs fact_workers_monthly_activity__total_changed_job_titles %}
The total occurrences of a job title changed throughout a given month
{% enddocs %}

{% docs fact_workers_monthly_activity__total_key_hires %}
The total key hires on a given month. A key hire would be a worker that has some of these words in their job title: president, director or head
{% enddocs %}
