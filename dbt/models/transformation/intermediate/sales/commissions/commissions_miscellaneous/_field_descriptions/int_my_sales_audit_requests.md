# int_my_sales_audit_requests

{% docs int_my_sales_audit_requests__unique_key %}
A unique key generated using coalesce of the uid or the id of the credit row in the raw table. This is needed to create a identider that can be used to pivot the overwrites (there can be multiple on the same uid) and the additions (don't have a uid) into one row per uid/addition.
{% enddocs %}

{% docs int_my_sales_audit_requests__uid %}
The credit uid from the rpt_sales_crediting_arr table. This is blank for any additional credits being approved. 
{% enddocs %}

{% docs int_my_sales_audit_requests__organization_id %}
The organization id from admin. This is provided for any audit requests of adjutsment_type = 'Addition'. It will be blank for all other adjustment_types
{% enddocs %}

{% docs int_my_sales_audit_requests__credited_owner_email %}
The owner email as provided by the audit table for any additions as well as any overwrites where the email is changed 
{% enddocs %}

{% docs int_my_sales_audit_requests__credited_arr %}
Provided by the raw table for all additions and for overwrites where the arr is adjusted
{% enddocs %}

{% docs int_my_sales_audit_requests__crediting_value_rule %}
Provided by the raw table for all additions. It will be blank for any overwrites. This gives the product code for the credit
{% enddocs %}

{% docs int_my_sales_audit_requests__crediting_month %}
Provided by the raw table for all additions. It will be blank for any overwrites. Gives the month the credit is due
{% enddocs %}

{% docs int_my_sales_audit_requests__credit_at%}
Provided by the raw table for all additions. It will be blank for any overwrites. Gives the date the invoice is paid and therefore the credit is due
{% enddocs %}

{% docs int_my_sales_audit_requests__crediting_status %}
Provided by the raw table for all additions and for overwrites where the status is adjusted. This can be 'New' or 'Expansion' and tells us if the credit was due (invoice paid) within the org's crediting window or not
{% enddocs %}

{% docs int_my_sales_audit_requests__product_credit_type %}
For bookings only - determines if the credit is cross-sell or existing product
{% enddocs %}

{% docs int_my_sales_audit_requests__first_payment_date %}
For bookings only - first date of payment of the order form
{% enddocs %}

{% docs int_my_sales_audit_requests__signed_date %}
For bookings only - date the order form was signed
{% enddocs %}

{% docs int_my_sales_audit_requests__product_name_sfdc %}
For bookings only - the salesforce product name for the credit
{% enddocs %}

{% docs int_my_sales_audit_requests__year_1 %}
For bookings only - the order form value for year 1
{% enddocs %}

{% docs int_my_sales_audit_requests__year_2 %}
For bookings only - the order form value for year 2
{% enddocs %}

{% docs int_my_sales_audit_requests__year_3 %}
For bookings only - the order form value for year 3
{% enddocs %}

{% docs int_my_sales_audit_requests__year_4 %}
For bookings only - the order form value for year 4
{% enddocs %}

{% docs int_my_sales_audit_requests__year_5 %}
For bookings only - the order form value for year 5
{% enddocs %}
