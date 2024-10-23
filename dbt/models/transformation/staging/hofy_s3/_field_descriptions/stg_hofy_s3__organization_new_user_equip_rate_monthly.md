{% docs stg_hofy_s3__organization_new_user_equip_rate_monthly__hofy_organization_id %}
Organization ID
{% enddocs %}

{% docs stg_hofy_s3__organization_new_user_equip_rate_monthly__count_employees_added %}
Count of employees added to the customer organization according to HRIS integration data
{% enddocs %}

{% docs stg_hofy_s3__organization_new_user_equip_rate_monthly__count_first_laptops_issued %}
Count of first laptops per user issued to this customer. We dont count laptops that are issued to employees that have already had one laptop from hofy.
{% enddocs %}

{% docs stg_hofy_s3__organization_new_user_equip_rate_monthly__date_month %}
Month in which the employees were added / laptops issued
{% enddocs %}

{% docs stg_hofy_s3__organization_new_user_equip_rate_monthly__frac_new_employees_issued_with_laptops %}
Metric of count_first_laptops_issued / count_employees added. This gives a measure of how much the customer is using Hofy to equip it's new hires.
{% enddocs %}
