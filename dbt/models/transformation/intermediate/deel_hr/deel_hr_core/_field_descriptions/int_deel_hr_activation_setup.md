# int_deel_hr_activation_setup

{% docs int_deel_hr_activation_setup__has_setup_moment_on_date %}
This flag indicates whether the organization has reached a "setup moment" on a given date and is immutable going forward. A setup moment occurs when the following conditions are met:

1. The percentage of active workers on Deel is greater than or equal to 80% of the total workforce.
2. The organization has active workers associated with GP or HRIS integrations.
3. The organization has not used an HRIS integration in the last 90 days.
{% enddocs %}

{% docs int_deel_hr_activation_setup__is_deel_hr_active_on_date %}
If the org-date is present in the staging table stg_deel_hr__usage
{% enddocs %}

{% docs int_deel_hr_activation_setup__company_size_segment %}
Company segment size as per base_organization table
{% enddocs %}

{% docs int_deel_hr_activation_setup__has_workforce_data %}
If this flag is false it means the null total_workforce was filled using the minimum company size of the segment
{% enddocs %}

{% docs int_deel_hr_activation_setup__total_workforce %}
Workforce size, coalesced from various sources
{% enddocs %}

{% docs int_deel_hr_activation_setup__active_count %}
Comes directly from stg_deel_hr__usage table. Daily active workers
{% enddocs %}

{% docs int_deel_hr_activation_setup__workforce_source %}
The source of the total workforce information (e.g. cognism, user inputed data)
{% enddocs %}

{% docs int_deel_hr_activation_setup__percentage_workers_on_deel %}
Active_count / total_workforce
{% enddocs %}

{% docs int_deel_hr_activation_setup__has_workforce_decreased %}
Whether the org workforce has decreased compared to previous date
{% enddocs %}

{% docs int_deel_hr_activation_setup__have_active_workers_increased %}
Whether the org's active workers on deel have increased compared to previous date
{% enddocs %}

{% docs int_deel_hr_activation_setup__n_days_from_deel_hr_first_snapshot %}
Number of days from the first snapshot (first date in which Deel HR was enabled)
{% enddocs %}

{% docs int_deel_hr_activation_setup__n_days_from_first_workforce_data %}
Number of days from the first date in which total workforce is present
{% enddocs %}

{% docs int_deel_hr_activation_setup__setup_reached_reason %}
The cause of the Setup moment achievement
{% enddocs %}

{% docs int_deel_hr_activation_setup__workforce_source_on_setup_date %}
Workforce source on the date the company reached Setup moment
{% enddocs %}

{% docs int_deel_hr_activation_setup__is_percentage_workers_on_deel_above_threshold %} This flag indicates whether the percentage of active workers on Deel is greater than or equal to 80% of the total workforce. It is calculated as active_count / total_workforce >= 0.8.
{% enddocs %}

{% docs int_deel_hr_activation_setup__has_gp_or_hris_active_workers %}
This flag indicates whether the organization has active workers associated with either GP (Global Payroll) or HRIS (Human Resource Information System) integrations on the given date. t is derived from the orgs_with_gp_hris CTE, which checks if the count of distinct hris_profile_id is greater than 0.
{% enddocs %}

{% docs int_deel_hr_activation_setup__has_used_hris_integration_l90d %}
This flag indicates whether the organization has successfully used an HRIS integration in the last 90 days. It is derived from the orgs_with_active_hris_integrations CTE, which checks for successful HRIS syncs within the specified time frame. The flag is set to true if the organization has at least one successful sync; otherwise, it is false.
{% enddocs %}

{% docs int_deel_hr_activation_setup__is_matching_setup_conditions %}
This flag indicates whether the organization meets the setup conditions on a given date. The setup conditions are as follows:
1. The percentage of active workers on Deel is greater than or equal to 80% of the total workforce.
2. The organization has active workers associated with GP or HRIS integrations.
3. The organization has not used an HRIS integration in the last 90 days.
{% enddocs %}