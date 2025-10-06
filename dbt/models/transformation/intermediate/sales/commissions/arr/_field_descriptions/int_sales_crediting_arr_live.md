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

{% docs int_sales_crediting_arr_live__crediting_owner_subtype %}
The subtype for the crediting owner: null or `AE` for `CORE`; `GP`, `ENGAGE`, or `HRIS` for `SPECIALIST`
{% enddocs %}

{% docs int_sales_crediting_arr_live__core_credit_id %}
Represents the Core representative’s ID associated with the corresponding Specialist (null when the record refers to a Core rep)
{% enddocs %}

{% docs int_sales_crediting_arr_live__crediting_arr %}
Annualized Recurring Revenue (ARR) calculated by multiplying crediting_mrr by 12.
{% enddocs %}

{% docs int_sales_crediting_arr_live__crediting_owner_user_id %}
User ID of the credited sales rep, determined based on the crediting_owner_type and crediting_owner_subtype: core account owner for CORE, global payroll solutions consultant for SPECIALIST–GP, or HRIS solutions consultant for SPECIALIST–ENGAGE.
{% enddocs %}

{% docs int_sales_crediting_arr_live__revenue_stream_name %}
Descriptive name of the revenue stream. For HRIS credits (revenue_stream_id = -1), returns 'HRIS'. For all other revenue streams, returns the new_revenue_stream name from stg_deel_revenue__revenue_streams.
{% enddocs %}