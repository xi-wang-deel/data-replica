# fact_deel_it_monthly_service_uptake_cohorts

{% docs fact_deel_it_monthly_service_uptake_cohorts__date_month %}
The month for which the service uptake metrics are calculated. This represents the reporting period and is used as the primary time dimension for analyzing service adoption trends over time. The date is truncated to the first day of each month to ensure consistent monthly aggregation.
{% enddocs %}

{% docs fact_deel_it_monthly_service_uptake_cohorts__cohort_month %}
The month when organizations in this cohort first became active on the Deel IT platform. This is the starting point for cohort analysis and represents when organizations began their journey. Organizations are grouped by their activation month to enable cohort-based performance comparisons and retention analysis.
{% enddocs %}

{% docs fact_deel_it_monthly_service_uptake_cohorts__total_active_organizations %}
The total count of unique organizations that were active during the specified month. An organization is considered active if it had a status of 'active' on any day within that month. This metric provides the denominator for calculating averages and understanding the scale of platform adoption.
{% enddocs %}

{% docs fact_deel_it_monthly_service_uptake_cohorts__total_services_used_current_month %}
The sum of all services used across all organizations during the specified month. This represents the total service consumption on the platform for that month, regardless of which organization used which services. This metric helps understand overall platform utilization and service demand.
{% enddocs %}

{% docs fact_deel_it_monthly_service_uptake_cohorts__avg_services_per_org_current_month %}
The average number of services used per organization during the specified month. This is calculated by dividing total_services_used_current_month by total_active_organizations. This metric indicates the typical service adoption level and helps identify if organizations are expanding their service usage over time.
{% enddocs %}

{% docs fact_deel_it_monthly_service_uptake_cohorts__months_since_cohort_start %}
The number of months that have passed since the cohort_month (when organizations in this cohort first became active). This enables analysis of how service adoption evolves over time since activation. For example, month 1 represents the first month of activity, month 6 represents six months after activation, etc. This is crucial for understanding customer lifecycle and service expansion patterns.
{% enddocs %}
