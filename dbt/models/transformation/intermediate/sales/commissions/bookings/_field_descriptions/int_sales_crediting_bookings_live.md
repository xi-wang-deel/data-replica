# int_sales_crediting_bookings_live

{% docs int_sales_crediting_bookings_live__crediting_date %}
If the owner type is core and is_credited and is_monthly_in_arrears then signed_date
If the owner type is core and is_credited then first_payment_date
If the owner type is specialist then the first date of signed_date, first_contract_created_date
If the credit isn't credited and not is_payment_initiated then current_date
{% enddocs %}

{% docs int_sales_crediting_bookings_live__crediting_month %}
Month for crediting date 
{% enddocs %}

{% docs int_sales_crediting_bookings_live__is_credited %}
Boolean to determine if the order form is creditable or not. If the crediting owner is the core AE then he product needs to be credit eligible and either synced and payment initiated and has a valid contract or superseded OR it needs to be is_monthly_in_arrears = true and signed. 
If it's a specialist crediting owner then the product needs to be credit eligible and signed or synced
{% enddocs %}

{% docs int_sales_crediting_bookings_live__current_date_crediting_date %}
Adjusted crediting date to ensure data availability for the current day. If the crediting date is today, it is shifted back by one day to reflect the end-of-day snapshot logic.
{% enddocs %}