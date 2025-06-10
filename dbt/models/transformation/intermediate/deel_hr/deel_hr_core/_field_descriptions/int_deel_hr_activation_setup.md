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

{% docs int_deel_hr_activation_setup__is_percentage_workers_on_deel_above_threshold %}
Whether the active workers are >=80% of the workforce (for SMBs) or >=100% of the workforce (other segments)
{% enddocs %}
is_percentage_workers_on_deel_above_threshold
