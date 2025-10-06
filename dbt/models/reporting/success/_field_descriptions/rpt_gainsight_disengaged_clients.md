# rpt_gainsight_disengaged_clients

{% docs rpt_gainsight_disengaged_clients__id %}
Unique ID of the table. Grain to Account & Reporting Date
{% enddocs %}

{% docs rpt_gainsight_disengaged_clients__reporting_date %}
Reporting date of disengaged metrics
{% enddocs %}

{% docs rpt_gainsight_disengaged_clients__last_activity_date %}
Date of the last Gainsight activity before the reporting date
{% enddocs %}

{% docs rpt_gainsight_disengaged_clients__last_non_email_activity_date %}
Date of the last Gainsight activity that is not of 'Email' type before the reporting date
{% enddocs %}

{% docs rpt_gainsight_disengaged_clients__days_since_last_activity %}
Difference in days between reporting date and last activity date
{% enddocs %}

{% docs rpt_gainsight_disengaged_clients__days_since_last_non_email_activity %}
Difference in days between reporting date and last non Email activity date
{% enddocs %}

{% docs rpt_gainsight_disengaged_clients__is_last_day_of_month_or_today %}
Flag that defines if dat is the last day of the month or the current date
{% enddocs %}

{% docs rpt_gainsight_disengaged_clients__is_last_day_of_week_or_today %}
Flag that defines if dat is the last day of the week or the current date
{% enddocs %}

{% docs rpt_gainsight_disengaged_clients__is_disengaged_30_days %}
Defines if the organization is classified as disengaged by looking at a 30 days engagement window
{% enddocs %}

{% docs rpt_gainsight_disengaged_clients__engagement_window_length %}
Number of days in the engagement window. Defined by segment and SaaS revenue.
{% enddocs %}

{% docs rpt_gainsight_disengaged_clients__is_disengaged %}
Defines if the organization is classified as disengaged by looking at the assigned engagement window
{% enddocs %}

{% docs rpt_gainsight_disengaged_clients__is_low_engagement %}
Defines if the organization is classified Low Engagement by looking at the assigned engagement window. An organization is marked as low engagement if the only engament type event that happened in the engagememnt window was 'Email'.
{% enddocs %}

{% docs rpt_gainsight_disengaged_clients__is_high_engagement %}
Defines if the organization is classified as High Engagement by looking at the assigned engagement window
{% enddocs %}