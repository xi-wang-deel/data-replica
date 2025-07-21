# rpt_opportunity_year_dates

{% docs rpt_opportunity_year_dates__unique_key %}
Unique key made from `opportunity_id` and `order_form_year`.
{% enddocs %}

{% docs rpt_opportunity_year_dates__end_date_from_line_items %}
Maximum `end_date` from Opportunity Line Items in this opportunity_id and year.
Sometimes not used due to clear signs of bad data.
{% enddocs %}

{% docs rpt_opportunity_year_dates__opportunity_length_years %}
Maximum `order_form_year` in the Line Items.
{% enddocs %}

{% docs rpt_opportunity_year_dates__order_form_year %}
The year of the Order Form (starts at 1).
{% enddocs %}

{% docs rpt_opportunity_year_dates__start_date_from_line_items %}
Minimum `end_date` from Opportunity Line Items in this opportunity_id and year.
Sometimes not used due to clear signs of bad data.
{% enddocs %}

{% docs rpt_opportunity_year_dates__order_form_year_end_date %}
The end of the the order form year.
{% enddocs %}

{% docs rpt_opportunity_year_dates__order_form_year_start_date %}
The start date of the order form year.
{% enddocs %}