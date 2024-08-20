# int_organization_existing_products_monthly

{% docs int_organization_existing_products_monthly__organization_id %}
The organization id from admin 
{% enddocs %}

{% docs int_organization_existing_products_monthly__account_id %}
The Salesforce account id of the organization
{% enddocs %}

{% docs int_organization_existing_products_monthly__product_category_comp %}
The product category specific to sales comp - this does not match core right now - which has had a previous invoice paid in the last 6 months
{% enddocs %}

{% docs int_organization_existing_products_monthly__product_code %}
The specific product code that has had a previous invoice paid in the last 6 months
{% enddocs %}

{% docs int_organization_existing_products_monthly__product_name_id%}
The product id from salesforce for the product code above
{% enddocs %}

{% docs int_organization_existing_products_monthly__is_existing_product%}
Boolean to say if the product has been active in the last 6 months
{% enddocs %}

{% docs int_organization_existing_products_monthly__interval_month %}
The month with whether each product group has been active within the last 6 months
{% enddocs %}

{% docs int_organization_existing_products_monthly_last_paid_date%}
The latest paid date for that product
{% enddocs %}
