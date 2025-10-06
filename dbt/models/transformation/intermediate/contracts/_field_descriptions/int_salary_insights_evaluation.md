# int_salary_insights_evaluation

{% docs int_salary_insights_evaluation__contract_id %}
Unique identifier of the contract. Used to join with contract-level information.
{% enddocs %}

{% docs int_salary_insights_evaluation__salary_insight_evaluation_score %}
Numerical score calculated as `1 - abs(salary_usd - median) / median`, indicating the proximity between the contract salary and the market median for the same job title, country, and seniority level at the time the contract was created.
{% enddocs %}

{% docs int_salary_insights_evaluation__is_salary_insight_match %}
Boolean flag indicating whether the contract salary is considered a match to the market insight. Defined as `TRUE` if the salary_insight_evaluation_score is greater than or equal to 0.7.
{% enddocs %}

{% docs int_salary_insights_evaluation__confidence %}
Qualitative categorization of salary alignment based on the evaluation score:
- `'high'` if score ≥ 0.9  
- `'medium'` if 0.7 ≤ score < 0.9  
- `'low'` if score < 0.5
{% enddocs %}