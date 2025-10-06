# int_lifecycle_evergreen_targets

{% docs int_lifecycle_evergreen_targets__unique_key %}
Surrogate key of (reporting_date, campaign_id). One row per campaign per day.
{% enddocs %}

{% docs int_lifecycle_evergreen_targets__reporting_date %}
Calendar date within the projection_month. Targets are evenly distributed across all days of the month.
{% enddocs %}

{% docs int_lifecycle_evergreen_targets__campaign_id %}
Braze evergreen campaign identifier from the projections sheet.
{% enddocs %}

{% docs int_lifecycle_evergreen_targets__campaign_name %}
Human-readable campaign label from the projections sheet.
{% enddocs %}

{% docs int_lifecycle_evergreen_targets__sqo_target_monthly %}
Monthly SQO projection (sqo_projection) for the campaign.
{% enddocs %}

{% docs int_lifecycle_evergreen_targets__sqo_target_daily %}
Daily SQO pacing target computed as sqo_target_monthly / days_in_month.
{% enddocs %}

{% docs int_lifecycle_evergreen_targets__days_in_month %}
Number of calendar days in the month, from int_date.
{% enddocs %}

{% docs int_lifecycle_evergreen_targets__current_month_multiplier %}
Pacing helper for current month: dayofmonth(current_date) / days_in_month when in the current month, else 1.
{% enddocs %}