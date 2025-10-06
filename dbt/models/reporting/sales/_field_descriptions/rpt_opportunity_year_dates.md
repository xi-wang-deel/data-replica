# rpt_opportunity_year_dates

{% docs rpt_opportunity_year_dates__unique_key %}
Unique key made from `opportunity_id` and `order_form_year`.
{% enddocs %}

{% docs rpt_opportunity_year_dates__opportunity_length_years %}
Maximum `order_form_year` in the Line Items.
{% enddocs %}

{% docs rpt_opportunity_year_dates__order_form_year %}
The year of the Order Form (starts at 1).
{% enddocs %}

{% docs rpt_opportunity_year_dates__year_end_date_from_line_items %}
Maximum `end_date` from Opportunity Line Items in this Opportunity and Year.
Used in the `order_form_year_end_date` calculation.
{% enddocs %}

{% docs rpt_opportunity_year_dates__year_start_date_from_line_items %}
Minimum `start_date` from Opportunity Line Items in this Opportunity and Year.
Used in the `order_form_year_start_date` calculation.
{% enddocs %}

{% docs rpt_opportunity_year_dates__order_form_end_date_from_line_items %}
Order Form End Date calculated as the maximum end date from all Line Items in this Opportunity.
Does not always align with the stated Order Form End Date.
{% enddocs %}

{% docs rpt_opportunity_year_dates__order_form_start_date_from_line_items %}
Order Form Start Date calculated as the minimum start date from all Line Items in this Opportunity.
Does not always align with the stated Order Form Start Date.
{% enddocs %}

{% docs rpt_opportunity_year_dates__year_1_end_date_from_line_items %}
The maximum end date from Year 1 Opportunity Line Items.
{% enddocs %}

{% docs rpt_opportunity_year_dates__prev_max_year_end_date %}
Maximum end date from the previous year's Opportunity Line Items.
Only used for calculation purposes.
{% enddocs %}

{% docs rpt_opportunity_year_dates__next_min_year_start_date %}
Minimum start date from the next year's Opportunity Line Items.
Only used for calculation purposes.
{% enddocs %}

{% docs rpt_opportunity_year_dates__has_bad_line_item_data %}
If years in the order form have missing start and end dates, or if any of the years overlap.
{% enddocs %}

{% docs rpt_opportunity_year_dates__is_offset_end_date_valid_for_all_years %}
Flag indicating whether calculating each year's end date by adding n year offsets to year_1_end_date_from_line_items would generate valid end dates,
meaning these end dates are always less than or equal the order_form_end_date_from_line_items.
True means we can use this offset method as the fallback calculation to generate new start and end dates for each year.
{% enddocs %}

{% docs rpt_opportunity_year_dates__order_form_year_end_date %}
The calculated end date of the order form year.
If the line item data is determined to be invalid and unfixable, uses the same order form end date for all years,
meaning it is possible for `order_form_year_end_date`s to overlap in the same opportunity.
{% enddocs %}

{% docs rpt_opportunity_year_dates__order_form_year_start_date %}
The calculated start date of the order form year.
If the line item data is determined to be invalid and unfixable, uses the same order form start date for all years,
meaning it is possible for `order_form_year_start_date`s to overlap in the same opportunity.
{% enddocs %}