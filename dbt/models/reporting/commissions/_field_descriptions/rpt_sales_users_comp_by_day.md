# rpt_sales_users_comp_by_day

{% docs rpt_sales_users_comp_by_day_unique_key %}
Unique key generated using date, user_id, organization_id and primary_product_code
{% enddocs %}

{% docs rpt_sales_users_comp_by_day__date %}
Interval of days
{% enddocs %}

{% docs rpt_sales_users_comp_by_day__sales_rep_user_id %}
Salesforce users who are currently active and have a sales role of AE or GWC  
{% enddocs %}

{% docs rpt_sales_users_comp_by_day__sales_rep_name %}
Name of the user above
{% enddocs %}

{% docs rpt_sales_users_comp_by_day__organization_id %}
Organization_id from the rpt_sales_crediting_arr and rpt_sales_crediting_bookings tables
{% enddocs %}

{% docs rpt_sales_users_comp_by_day__primary_product %}
This is mapped from the crediting_value_rule and product_category_comp to match the primary codes used by the rest of the business
{% enddocs %}

{% docs rpt_sales_users_comp_by_day__credited_segment %}
The region of the credit owner at the time of the credit
{% enddocs %}

{% docs rpt_sales_users_comp_by_day__credited_region %}
The region of the credit owner at the time of the credit
{% enddocs %}

{% docs rpt_sales_users_comp_by_day__credited_sub_region %}
The subregion of the credit owner at the time of the credit
{% enddocs %}

{% docs rpt_sales_users_comp_by_day__credited_owner_team %}
The team of the credit owner at the time of the credit
{% enddocs %}

{% docs rpt_sales_users_comp_by_day__credited_owner_email %}
Email of the credit owner
{% enddocs %}

{% docs rpt_sales_users_comp_by_day__credited_owner_manager %}
Manager of the user at the time of the credit
{% enddocs %}

{% docs rpt_sales_users_comp_by_day__credited_owner_current_manager_email_deelhr %}
DeelHR manager details - this is the current manager not the one at the time of the credit
{% enddocs %}

{% docs rpt_sales_users_comp_by_day__credited_owner_job_title %}
The job title of the credit owner at the time of the credit
{% enddocs %}

{% docs rpt_sales_users_comp_by_day__arr %}
Sum of all ARR from year 1 of rpt_sales_crediting_bookings and credited_arr in rpt_sales_crediting_arr 
{% enddocs %}

{% docs rpt_sales_users_comp_by_day__arr_expansion %}
If the credit_status in rpt_sales_crediting_arr = 'Expansion' then sum the credited_arr
{% enddocs %}

{% docs rpt_sales_users_comp_by_day__arr_new_business %}
If the credit_status in rpt_sales_crediting_arr = 'New' then sum the credited_arr
{% enddocs %}

{% docs rpt_sales_users_comp_by_day__acv_cross_sell %}
If product_credit_type in rpt_sales_crediting_bookings = 'cross_sell' then sum the year_1 arr
{% enddocs %}

{% docs rpt_sales_users_comp_by_day__acv_lock_in %}
If product_credit_type in rpt_sales_crediting_bookings = 'existing_business' then sum the year_1 arr
{% enddocs %}
