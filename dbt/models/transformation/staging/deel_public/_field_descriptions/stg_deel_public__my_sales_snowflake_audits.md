# stg_deel_public__my_sales_snowflake_audits

{% docs stg_deel_public__my_sales_snowflake_audits__my_sales_snowflake_audit_id %}
The ID from admin for each approved credit 
{% enddocs %}

{% docs stg_deel_public__my_sales_snowflake_audits__uid %}
The credit uid from the rpt_sales_crediting_arr table. This is blank for any additional credits being approved. 
{% enddocs %}

{% docs stg_deel_public__my_sales_snowflake_audits__requested_by_admin_user_id %}
The user id from admin of the sales rep requesting the credit audit
{% enddocs %}

{% docs stg_deel_public__my_sales_snowflake_audits__approved_by_admin_user_id %}
The user id from admin of the person from revops approving the credit audit in mysales
{% enddocs %}

{% docs stg_deel_public__my_sales_snowflake_audits__topic %}
ARR or bookings. Tells us whichof the compensation credit tables this audit refers to
{% enddocs %}

{% docs stg_deel_public__my_sales_snowflake_audits__adjustment_type %}
The type of audit request: Overwrite, Addition or Deletion
{% enddocs %}

{% docs stg_deel_public__my_sales_snowflake_audits__request_created_at %}
The  timestamp that the audit request was created in mysales by the sales rep
{% enddocs %}

{% docs stg_deel_public__my_sales_snowflake_audits__request_approved_at %}
The  timestamp that the audit request was approved in mysales by the revops rep
{% enddocs %}

{% docs stg_deel_public__my_sales_snowflake_audits__created_at %}
The  timestamp that the audit request row was created
{% enddocs %}

{% docs stg_deel_public__my_sales_snowflake_audits__updated_at %}
The  timestamp that the audit request row was updated
{% enddocs %}

{% docs stg_deel_public__my_sales_snowflake_audits__meta_data %}
JSON object containing all updated information for overwrites (currently credited_owner_email, credited_arr, credit_status) and the information needed for any additions (organization_id, credited_arr, contract_category, crediting_status, credited_owner_email)
{% enddocs %}

{% docs stg_deel_public__my_sales_snowflake_audits__parsed_meta_data %}
parsed JSON object above
{% enddocs %}
