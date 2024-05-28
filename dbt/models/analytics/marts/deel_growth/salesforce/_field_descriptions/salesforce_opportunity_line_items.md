# salesforce_opportunity_line_items
{% docs salesforce_opportunity_line_items__is_first_start_year %}
True if the year of the order form start date is the first for the opportunity the line item is for
{% enddocs %}

{% docs salesforce_opportunity_line_items__is_first_invoice_year %}
True if the year of the first_invoice_date is the first for the opportunity the line item is for
{% enddocs %}

{% docs salesforce_opportunity_line_items__product_opportunity_type %}
For the opportunity + primary product combination in question:
- New Business if the opportunity has type = 'New Business'
- Upsell if the account has had a previous Closed Won opportunity for the same primary product
- Cross-Sell if the opportunity is not New Business and the account has not had a previous Closed Won opportunity for the same primary product
{% enddocs %}
