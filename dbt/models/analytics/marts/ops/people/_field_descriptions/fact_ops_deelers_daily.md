# fact_ops_deelers_daily

## Primary key

## IDs

## Strings

{% docs fact_ops_deelers_daily__role_type %}
Simplified job title. If there are less than 3 in a department/role then this is set to 'Other'
{% enddocs %}

{% docs fact_ops_deelers_daily__ooo_date_category %}
Category describing the ooo date relative to an absence instance: 'start', 'end', or 'in_between'.
{% enddocs %}

## Dates



## Boolean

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

{% docs fact_ops_deelers_daily__is_ooo_start_date %}
Boolean indicating if the `base_date` is the start date of an Out of Office (OOO) instance.
{% enddocs %}

{% docs fact_ops_deelers_daily__is_ooo_end_date %}
Boolean indicating if the `base_date` is the end date of an Out of Office (OOO) instance.
{% enddocs %}

{% docs fact_ops_deelers_daily__is_ooo_in_between_start_and_end_date %}
Boolean indicating if the `base_date` is a day between the start and end dates of a multi-day an Out of Office (OOO) instance.
{% enddocs %}

## Numerics

{% docs fact_ops_deelers_daily__monthly_role_type_count %}
The count of workers with the same `role_type` within the `base_month`.
{% enddocs %}

{% docs fact_ops_deelers_daily__cumulative_ooo_days_ytd %}
The cumulative count of Out of Office (OOO) days taken by the worker from the beginning of the year to the `base_date`.
{% enddocs %}

{% docs fact_ops_deelers_daily__cumulative_distinct_ooo_instances_ytd %}
The cumulative count of distinct Out of Office (OOO) instances (periods) taken by the worker from the beginning of the year to the `base_date`.
{% enddocs %}

{% docs fact_ops_deelers_daily__ooo_instance_day_index %}
The day number within a specific Out of Office (OOO) instance (e.g., 1 for the first day, 2 for the second, etc.).
{% enddocs %}