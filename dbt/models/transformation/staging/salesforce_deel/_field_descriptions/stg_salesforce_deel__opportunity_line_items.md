# stg_salesforce_deel__opportunity_line_items

{% docs stg_salesforce_deel_opportunity_line_items__opportunity_id %}
Identifier for an opportunity in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__line_item_id %}
Identifier for a line item (i.e. a product) under an opportunity in Salesforce
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__product_code %}
The type of product the line item is for, eg "EOR", "IC"
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__line_item_name %}
The name of the line item
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__line_item_quantity %}
The number of forecasted items needed for this opportunity. Note: this is set by sales when the opportunity is created, 
and we currently have no way of confirming how many items were actually used 
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__line_item_quantity_first_pay_cycle %}
The number of forecasted items needed for this opportunity during the first pay cycle only. Note: This is not always 
fulfilled
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__line_item_unit_price %}
The price per unit paid by the customer in question, after discounts
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__line_item_list_price %}
The list price per unit before discounts, may change for individual customers 
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__total_price %}
Total dollars for the line item.
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__line_item_country_name %}
The country that the line item applies to
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__line_item_created_at %}
The time when the line item was created
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__line_item_last_modified_at %}
The last time the line item was modified
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__first_invoice_date %}
The date of the first invoice for each line item 
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__order_form_year %}
In Dealhub, different years of a deal are recorded as separate line items. This tells us the year that the line item is 
for (e.g. "Year 1")
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__net_price %}
The price for one unit, for one month
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__expected_mrr %}
The price for the whole line item, for one month
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__order_form_minimum_payment %}
Minimum payment for the line item
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__order_form_duration %}
The duration of the line item, in months
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__count_parallel_runs %}
Count of parallel runs associated with the opportunity line item.
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__order_form_start_date %}
The first date for which the deal is active
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__order_form_end_date %}
The last date for which the deal is active
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__cross_sell_eligibility %}
Stamp that defines if product is considered `Existing` or `Cross-Sell` to the Account, at the time of line item creation
{% enddocs %}

{% docs stg_salesforce_deel_opportunity_line_items__entity_type %}
Defines the type of GP entity linked to the product
{% enddocs %}
