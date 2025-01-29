# int_sales_crediting_bookings_deel_it

{% docs int_sales_crediting_bookings_deel_it__uid %}
UID created from organization_id, opportunity_id, product_name_sfdc
{% enddocs %}

{% docs int_sales_crediting_bookings_deel_it__product_category_comp %}
Product category from business_units_product_code_mapping
{% enddocs %}

{% docs int_sales_crediting_bookings_deel_it__product_credit_type %}
when cross_sell_eligibility = 'existing' then 'existing_product, when pcm.product_category_comp = 'OTHER' then 'na' or
when cross_sell_eligibility = 'cross-sell' then 'cross_sell'
{% enddocs %}

{% docs int_sales_crediting_bookings_deel_it__is_product_sor %}
Flag from business_units_product_code_mapping
{% enddocs %}

{% docs int_sales_crediting_bookings_deel_it__is_product_credit_eligible %}
Flag from business_units_product_code_mapping
{% enddocs %}

{% docs int_sales_crediting_bookings_deel_it__first_contract_created_date %}
This is the signed date for Deel it bookings
{% enddocs %}

{% docs int_sales_crediting_bookings_deel_it__first_payment_date %}
This is the signed date for Deel it bookings
{% enddocs %}

{% docs int_sales_crediting_bookings_deel_it__year_1 %}
Aggregated total price for year 1 grouped by opportunity, product etc.
{% enddocs %}

{% docs int_sales_crediting_bookings_deel_it__total_commitment_usd %}
Aggregation of year_1, 2, 3, 4, & 5
{% enddocs %}

{% docs int_sales_crediting_bookings_deel_it__has_valid_contract %}
Is_signed for deel it bookings
{% enddocs %}

{% docs int_sales_crediting_bookings_deel_it__is_closed_won %}
Boolean that looks at opp stage. True if = 'Closed/Won'
{% enddocs %}

{% docs int_sales_crediting_bookings_deel_it__is_synced %}
Is_signed for deel it bookings
{% enddocs %}

{% docs int_sales_crediting_bookings_deel_it__is_payment_initiated %}
Is_signed for deel it bookings
{% enddocs %}




