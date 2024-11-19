# int_deel_sales_employee_quotas

{% docs int_deel_sales_employee_quotas__unique_key %}
Unique Id for the table created from captivateiq_assumptions_id & quota field
{% enddocs %}

{% docs int_deel_sales_employee_quotas__quota_category %}
Bookings or ARR
{% enddocs %}

{% docs int_deel_sales_employee_quotas__quota_sub_category %}
New Business or Expansion
{% enddocs %}

{% docs int_deel_sales_employee_quotas__employee_start_date %}
Start date of the employee as captured in CaptivateIQ. We take the latest start date if there are multiple
{% enddocs %}

{% docs int_deel_sales_employee_quotas__quota_month_start_date %}
The month start of the quota. Note that quarterly, semi-annual and annual quotas are mapped to individual months here to allow for reporting at the month level
{% enddocs %}

{% docs int_deel_sales_employee_quotas__monthly_quota_value %}
Quota value for the month. This removes the ramping % added to the quota in CaptivateIQ
{% enddocs %}

{% docs int_deel_sales_employee_quotas__monthly_quota_weighting %}
Weighting as per captured in CaptivateIQ
{% enddocs %}

{% docs int_deel_sales_employee_quotas__monthly_quota_ramping %}
Ramping as per captured in CaptivateIQ
{% enddocs %}
