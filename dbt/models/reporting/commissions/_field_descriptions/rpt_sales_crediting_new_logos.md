# rpt_sales_crediting_new_logos

{% docs rpt_sales_crediting_new_logos__uid %}
Unique ID of the credit record in the New Logo table. Unqiue to Organization ID & Crediting Month
{% enddocs %}

{% docs rpt_sales_crediting_new_logos__source %}
Source of the New Logo crediting record. Either `arr` or `bookings`
{% enddocs %}

{% docs rpt_sales_crediting_new_logos__original_record_uid %}
Original UID of the crediting record in the source table
{% enddocs %}

{% docs rpt_sales_crediting_new_logos__contract_ids %}
List of contract IDs included in the credit record. Core or Agreement Contracts for `arr` and Prepaid Billing contracts for `bookings`
{% enddocs %}

{% docs rpt_sales_crediting_new_logos__product %}
STandardized product name between arr and bookings source tables
{% enddocs %}

{% docs rpt_sales_crediting_new_logos__is_product_sor %}
Defines if the credited product is SoR (GP, USP, PEO). SoR credit records will overwrite any new logo Core credit
{% enddocs %}

{% docs rpt_sales_crediting_new_logos__credited_owner_id %}
SFDC User ID of the credited owner in the source table
{% enddocs %}

{% docs rpt_sales_crediting_new_logos__credited_owner_name %}
SFDC Name of the credited owner in the source table
{% enddocs %}

{% docs rpt_sales_crediting_new_logos__credited_owner_email %}
SFDC email of the credited owner in the source table
{% enddocs %}

{% docs rpt_sales_crediting_new_logos__last_payment %}
Date of the Organization's last payment. Used to define if it's returning after 6 months
{% enddocs %}

{% docs rpt_sales_crediting_new_logos__months_since_last_payment %}
Number of months since the Organization's last payment
{% enddocs %}

{% docs rpt_sales_crediting_new_logos__last_credit_at %}
Date of the last credit record associated to the Organization, both `arr` or `bookings`
{% enddocs %}

{% docs rpt_sales_crediting_new_logos__month_since_last_credit %}
Number of months since Organization's last credit record
{% enddocs %}