# fact_ops_deelers_daily

{% docs fact_ops_deelers_daily__role_type %}
Simplified job title. If there are less than 3 in a department/role then this is set to 'Other'
{% enddocs %}

{% docs fact_ops_deelers_daily__is_active_role_type %}
Boolean to indicate if the role type actively works on ops tasks. This is often false for managers and department leads.
{% enddocs %}

{% docs fact_ops_deelers_daily__moved_into_cogs_this_day %}
Boolean to indicate if the employee moved into COGS department on this day. This is not the same as them being hired, as they already had a contract but were in a different department.
{% enddocs %}

{% docs fact_ops_deelers_daily__moved_out_of_cogs_this_day %}
Boolean to indicate if the employee moved out of COGS department on this day. This is not the same as them being terminated, as they still have a contract but are now in a different department.
{% enddocs %}

{% docs fact_ops_deelers_daily__moved_into_cogs_this_month %}
Boolean to indicate if the employee moved into COGS department on this month. This is not the same as them being hired, as they already had a contract but were in a different department.
{% enddocs %}

{% docs fact_ops_deelers_daily__moved_out_of_cogs_this_month %}
Boolean to indicate if the employee moved out of COGS department on this month. This is not the same as them being terminated, as they still have a contract but are now in a different department.
{% enddocs %}

{% docs fact_ops_deelers_daily__is_active_end_of_month_or_now %}
Boolean to indicate if the employee is active at the end of the month. For the current month, it indicates if they are currently active.
{% enddocs %}

{% docs fact_ops_deelers_daily__is_ooo_on_this_date %}
Boolean to indicate if the employee is Out of Office on this date
{% enddocs %}