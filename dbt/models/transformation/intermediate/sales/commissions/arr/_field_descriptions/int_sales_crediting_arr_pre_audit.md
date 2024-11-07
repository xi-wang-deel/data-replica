# int_sales_crediting_arr_pre_audit

{% docs int_sales_crediting_arr_pre_audit__uid %}
uid taken from each of the crediting input models: core, contract_based, revenue_based and incremental_based and partition date of the incremental table
{% enddocs %}

{% docs int_sales_crediting_arr_pre_audit__is_credit_within_exception %}
Boolean for when the credit is outside the crediting window end but within the end plus salesforce extension days 
{% enddocs %}

{% docs int_sales_crediting_arr_pre_audit__crediting_owner_id %}
Account owner at the time of the credit
{% enddocs %}

{% docs int_sales_crediting_arr_pre_audit__is_credited %}
True if is_credited_status_due and is_primary_territory are both true
{% enddocs %}

{% docs int_sales_crediting_arr_pre_audit__crediting_status %}
If the crediting role is expansion then expansion, when the crediting date is before the crediting window end then new otherwise expansion
{% enddocs %}

{% docs int_sales_crediting_arr_pre_audit__is_window_exception %}
If there's no salesforce exception days then false if is_credit_within_exception then true else false
{% enddocs %}

{% docs int_sales_crediting_arr_pre_audit__is_credit_status_due %}
If crediting role is expansion then true, if new business and crediting status is true, if crediting role is both then true else false
{% enddocs %}

{% docs int_sales_crediting_arr_pre_audit__is_audit_override %}
false for all - used in downstream tables
{% enddocs %}

{% docs int_sales_crediting_arr_pre_audit__audit_row_file %}
Null for all in this table - used in downstream 
{% enddocs %}

{% docs int_sales_crediting_arr_pre_audit__crediting_role %}
Uses the salesforce role to defne the crediting role for expansion or new business
{% enddocs %}
