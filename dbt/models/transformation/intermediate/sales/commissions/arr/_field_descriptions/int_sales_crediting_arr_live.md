# int_sales_crediting_arr_live

{% docs int_sales_crediting_arr_live__uid %}
uid taken from each of the crediting input models: core, contract_based, revenue_based and incremental_based
{% enddocs %}

{% docs int_sales_crediting_arr_live__is_primary_territory %}
Uses ae territory designation from salesforce accounts to determine if the account is in the owner's primary territory or not
{% enddocs %}

{% docs int_sales_crediting_arr_live__is_admin_synced %}
True if the account_id is completed in base organization
{% enddocs %}

{% docs int_sales_crediting_arr_live__current_date_crediting_date %}
Field used for joining onto salesforce_users_daily to give owner information for the current day
{% enddocs %}

{% docs int_sales_crediting_arr_live__crediting_month %}
Date trunc month of the crediting date
{% enddocs %}

{% docs int_sales_crediting_arr_live__crediting_owner_type %}
The type for the crediting owner, either `CORE` or `SPECIALIST`
{% enddocs %}

{% docs int_sales_crediting_arr_pre_audit__core_credit_id %}
Represents the Core representative’s ID associated with the corresponding Specialist (null when the record refers to a Core rep)
{% enddocs %}
