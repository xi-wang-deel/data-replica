 # rpt_order_form_opportunity_product_country_monthly

{% docs rpt_order_form_opportunity_product_country_monthly__unique_key %}
Unique key made up of Reporting Month, Organization ID, Opportunity ID, Primary Product Code, Product Code, Country Name.
Organization ID is required in the key because Opportunities can be split between Organizations.
Primary Product Code is required because admin-only OFs do not have product codes.
{% enddocs %}

{% docs rpt_order_form_opportunity_product_country_monthly__net_change_in_committed_recurring_revenue %}
The net change between this month and the previous month in committed recurring revenue.
{% enddocs %}

{% docs rpt_order_form_opportunity_product_country_monthly__net_change_in_committed_one_time_revenue %}
The net change between this month and the previous month in committed one-time revenue.
{% enddocs %}

{% docs rpt_order_form_opportunity_product_country_monthly__net_change_in_committed_primary_recurring_quantity %}
The net change between this month and the previous month in committed primary recurring quantity.
{% enddocs %}

{% docs rpt_order_form_opportunity_product_country_monthly__net_change_in_committed_quantity %}
The net change between this month and the previous month in committed quantity.
{% enddocs %}

{% docs rpt_order_form_opportunity_product_country_monthly__net_change_in_committed_revenue %}
The net change between this month and the previous month in committed revenue.
{% enddocs %}

{% docs rpt_order_form_opportunity_product_country_monthly__committed_recurring_revenue %}
Committed recurring revenue this month.
{% enddocs %}

{% docs rpt_order_form_opportunity_product_country_monthly__committed_one_time_revenue %}
Committed one-time revenue this month.
{% enddocs %}

{% docs rpt_order_form_opportunity_product_country_monthly__committed_primary_recurring_quantity %}
Committed quantity this month, but only for the main products that drive seat pricing. See the quantity_type field in rpt_order_form_line_items. Not available for admin-only order forms.
{% enddocs %}

{% docs rpt_order_form_opportunity_product_country_monthly__committed_quantity %}
Committed quantity this month. Not available for admin-only order forms.
{% enddocs %}

{% docs rpt_order_form_opportunity_product_country_monthly__committed_revenue %}
Total committed revenue (recurring and one-time) this month.
{% enddocs %}

{% docs rpt_order_form_opportunity_product_country_monthly__reporting_month %}
Grain includes the particular month to measure the commitment.
{% enddocs %}

{% docs rpt_order_form_opportunity_product_country_monthly__committed_revenue_end_month %}
For recurring products, it would be the first month that this Organization ID, Opportunity ID, Primary Product Code, Product Code, and Country Name
had Committed Revenue.
For one-time products, committed revenues only occur in the reporting month.
{% enddocs %}

{% docs rpt_order_form_opportunity_product_country_monthly__committed_revenue_start_month %}
For recurring products, it would be the last month that this Organization ID, Opportunity ID, Primary Product Code, Product Code, and Country Name
had Committed Revenue.
For one-time products, committed revenues only occur in the reporting month.
{% enddocs %}
