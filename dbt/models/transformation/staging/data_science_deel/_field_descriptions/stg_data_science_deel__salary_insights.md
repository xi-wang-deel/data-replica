# stg_data_science_deel__salary_insights

{% docs stg_data_science_deel__salary_insights__unique_key %}
A unique identifier combining `country`, `job_title`, `seniority_level`, and `calculated_at`.
Generated using `dbt_utils.generate_surrogate_key` to ensure row-level uniqueness.
{% enddocs %}

{% docs stg_data_science_deel__salary_insights__country %}
The country where the salary data applies.
{% enddocs %}

{% docs stg_data_science_deel__salary_insights__currency %}
The currency in which the salary is reported (e.g., USD, EUR).
{% enddocs %}

{% docs stg_data_science_deel__salary_insights__job_title %}
The original job title from the data.
{% enddocs %}

{% docs stg_data_science_deel__salary_insights__job_cluster %}
A standardized or grouped job title label used for clustering similar roles.
{% enddocs %}

{% docs stg_data_science_deel__salary_insights__seniority_level %}
The standardized seniority level of the role (e.g., junior, mid, senior).
{% enddocs %}

{% docs stg_data_science_deel__salary_insights__confidence %}
A qualitative indicator of how closely the observed salary aligns with predicted medians — e.g., 'high', 'medium', 'low'.
{% enddocs %}

{% docs stg_data_science_deel__salary_insights__confidence_value %}
A numerical score (between 0 and 1) representing how close the observed salary is to the predicted median.
Higher values mean closer alignment.
{% enddocs %}

{% docs stg_data_science_deel__salary_insights__inference %}
Boolean indicator showing whether the salary insight was generated using inference or based on original data.
{% enddocs %}

{% docs stg_data_science_deel__salary_insights__original_salary_count %}
The number of original (non-inferred) salary records used to generate the insights.
{% enddocs %}

{% docs stg_data_science_deel__salary_insights__combined_salary_count %}
Total number of salary data points used in the insight, including both original and synthetic/inferred.
{% enddocs %}

{% docs stg_data_science_deel__salary_insights__median %}
The median salary value computed from the salary distribution for a given role and country.
{% enddocs %}

{% docs stg_data_science_deel__salary_insights__d1 %}
The first decile (10th percentile) salary value.
{% enddocs %}

{% docs stg_data_science_deel__salary_insights__d9 %}
The ninth decile (90th percentile) salary value.
{% enddocs %}

{% docs stg_data_science_deel__salary_insights__calculated_at %}
The date on which the salary insight was calculated.
{% enddocs %}

{% docs stg_data_science_deel__salary_insights__saved_at %}
The date on which the salary insight was saved to the database.
{% enddocs %}

{% docs stg_data_science_deel__salary_insights__histogram %}
A JSON representation of the salary distribution histogram, often used for charting or bin-based analysis.
{% enddocs %}

{% docs stg_data_science_deel__salary_insights__deciles %}
A JSON object containing salary deciles from D1 to D9, giving a broader distribution view.
{% enddocs %}