# fact_ops_p4p_score_calculation

{% docs fact_ops_p4p_score_calculation__unique_key %}
Unique key combining employee and month.
{% enddocs %}

{% docs fact_ops_p4p_score_calculation__employee_email %}
Task assignee user email.
{% enddocs %}

{% docs fact_ops_p4p_score_calculation__employee_name %}
Name of the employee the metrics correspond to.
{% enddocs %}

{% docs fact_ops_p4p_score_calculation__manager_name %}
Name of the manager.
{% enddocs %}

{% docs fact_ops_p4p_score_calculation__manager_rating %}
Manager rating ranging from 0 to 5.
{% enddocs %}


{% docs fact_ops_p4p_score_calculation__manager_route %}
The hierarchy structure of the managers. It brings the name of every manager beginning from the direct manager all the way up to the CEO.
{% enddocs %}

{% docs fact_ops_p4p_score_calculation__reporting_month %}
Reporting month corresponding to the metrics.
{% enddocs %}

{% docs fact_ops_p4p_score_calculation__total_score %}
Total performance score for the employee and month, calculated from all the applicable individual KPIs for the performance period.
{% enddocs %}

{% docs fact_ops_p4p_score_calculation__subteam %}
The subteam the agent belongs to.
{% enddocs %}

{% docs fact_ops_p4p_score_calculation__team %}
The team the agent belongs to.
{% enddocs %}

{% docs fact_ops_p4p_score_calculation__team_route %}
The hierarchy structure of the team. Each entry in the team route is called tier, that can go to 1 to 6 tiers.
{% enddocs %}

{% docs fact_ops_p4p_score_calculation__kpi_scores %}
Array-object containing all the KPIs and scores that contributed to the total score.
{% enddocs %}

{% docs fact_ops_p4p_score_calculation__kpi_scores__kpi_id %}
ID of the KPI, without taking into consideration the way it will be used to calculate the score (for example, number of ZD tickets solved).
{% enddocs %}

{% docs fact_ops_p4p_score_calculation__kpi_scores__scoring_weight %}
Weight of the given KPI on the final score for a given performance cycle.
{% enddocs %}

{% docs fact_ops_p4p_score_calculation__kpi_scores__strategy %}
Strategy for the KPI value (either increase or decrease).
{% enddocs %}

{% docs fact_ops_p4p_score_calculation__kpi_scores__high_threshold %}
High threshold to be used in the calculation of the score.
{% enddocs %}

{% docs fact_ops_p4p_score_calculation__kpi_scores__kpi_value %}
Value of the KPI.
{% enddocs %}

{% docs fact_ops_p4p_score_calculation__kpi_scores__low_threshold %}
Low threshold to be used in the calculation of the score.
{% enddocs %}

{% docs fact_ops_p4p_score_calculation__kpi_scores__kpi_score %}
Calculated weighted performance score of the KPI, based on the applicable thresholds for the person's team and performance period.
{% enddocs %}

{% docs fact_ops_p4p_score_calculation__kpi_scores__scoring_instance %}
Unique key representing an individual KPI score for a given employee and month.
{% enddocs %}