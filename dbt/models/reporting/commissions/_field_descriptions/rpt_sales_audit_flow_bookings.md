# rpt_sales_audit_flow_bookings

{% docs rpt_sales_audit_flow_bookings__unique_key %}
A unique id created in this table from uid, topc, request_created_at, credits_owner_email and organization_id
{% enddocs %}

{% docs rpt_sales_audit_flow_bookings__uid %}
The credit uid from the rpt_sales_crediting_bookings table. This is blank for any additional credits being approved. 
{% enddocs %}

{% docs rpt_sales_audit_flow_bookings__adjustment_type %}
Overwrite or addition
{% enddocs %}

{% docs rpt_sales_audit_flow_bookings__request_created_at %}
The  timestamp that the audit request was created in mysales by the sales rep
{% enddocs %}

{% docs rpt_sales_audit_flow_bookings__is_superseding %}
False for all 
{% enddocs %}

{% docs rpt_sales_audit_flow_bookings__original_credited_owner_id %}
Adjusted owner id as per the audited owner email
{% enddocs %}

{% docs rpt_sales_audit_flow_bookings__total_commitment_usd %}
Aggregation of all the years
{% enddocs %}

{% docs rpt_sales_audit_flow_bookings__snapshot_date %}
current date 
{% enddocs %}

{% docs rpt_sales_audit_flow_bookings__is_live %}
True for all 
{% enddocs %}

{% docs rpt_sales_audit_flow_bookings__is_audit_override %}
True for all 
{% enddocs %}

{% docs rpt_sales_audit_flow_bookings__owner_meta_date %}
First date of signed or payment date given in the audit - used to join onto the user table
{% enddocs %}