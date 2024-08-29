# int_my_sales_audit_requests

{% docs int_my_sales_audit_requests__group_id %}
A coalesce of the uid or the id of the credit row in the raw table. This is used to join all overwrite requetss for one uid into one row as well as any additional credits into one row.
{% enddocs %}

{% docs int_my_sales_audit_requests__uid %}
The credit uid from the rpt_sales_crediting_arr table. This is blank for any additional credits being approved. 
{% enddocs %}

{% docs int_my_sales_audit_requests__topic %}
ARR or Bookings - tells us which of the compensation credit tables this audit request refers to
{% enddocs %}

{% docs int_my_sales_audit_requests__request_created_at %}
The  timestamp that the audit request was created in mysales by the sales rep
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

{% docs int_my_sales_audit_requests__contract_category %}
Provided by the raw table for all additions. It will be blank for any overwrites. This gives the product code for the contract type e.g. 'contractor’, ‘eor’, ‘organization’, ‘shield’, ‘gp', ‘engage’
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
