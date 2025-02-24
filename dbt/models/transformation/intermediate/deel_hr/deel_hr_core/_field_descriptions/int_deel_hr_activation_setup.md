# int_deel_hr_activation_setup

{% docs int_deel_hr_activation_setup__has_setup_moment_on_date %}
This flag is true from the date in which the company has onboarded in Deel HR 80% of its workers onwards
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
