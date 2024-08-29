# rpt_sales_audit_flow_arr

{% docs rpt_sales_audit_flow_arr__unique_key %}
A unique id created in this table from uid, topc, request_created_at and organization_id
{% enddocs %}

{% docs rpt_sales_audit_flow_arr__uid %}
The credit uid from the rpt_sales_crediting_arr table. This is blank for any additional credits being approved. 
{% enddocs %}

{% docs rpt_sales_audit_flow_arr__topic %}
ARR or Bookings - tells us which of the compensation credit tables this audit request refers to
{% enddocs %}

{% docs rpt_sales_audit_flow_arr__request_created_at %}
The  timestamp that the audit request was created in mysales by the sales rep
{% enddocs %}

{% docs rpt_sales_audit_flow_arr__organization_id %}
The organization id from admin. This is provided for any audit requests of adjutsment_type = 'Addition'. It will be blank for all other adjustment_types
{% enddocs %}

{% docs rpt_sales_audit_flow_arr__account_id %}
The Salesforce account id that is taken from base_organization.  It is only completed when we have an org_id for additional audits. It will be blank for all other adjustment_types
{% enddocs %}

{% docs rpt_sales_audit_flow_arr__company_name %}
Again, only completed for additional adjustment_types when we have an org_id. This takes a coalesce of the account_name or the admin company name
{% enddocs %}

{% docs rpt_sales_audit_flow_arr__credited_owner_email %}
The owner email as provided by the audit table for any additions as well as any overwrites where the email is changed 
{% enddocs %}

{% docs rpt_sales_audit_flow_arr__credited_owner_id %}
The owner salesforce user id captured using the email address
{% enddocs %}

{% docs rpt_sales_audit_flow_arr__crediting_role %}
The crediting role ('New business', 'Expansion', 'Both') taken from the salesforce role
 e.g. Global Workforce Consultant is mapped to 'Expansion'
 {% enddocs %}

{% docs rpt_sales_audit_flow_arr__credited_arr %}
Provided by the raw table for all additions and for overwrites where the arr is adjusted
{% enddocs %}

{% docs rpt_sales_audit_flow_arr__credited_mrr %}
Calculated in the code by taking the arr/12
{% enddocs %}

{% docs rpt_sales_audit_flow_arr__crediting_value_rule %}
Provided by the raw table for all additions. It will be blank for any overwrites. This gives the product code for the contract type e.g. 'eor_exclusivity, contractor, eor_benefits, entity_setup, gp_payroll_employee_fee' etc
{% enddocs %}

{% docs rpt_sales_audit_flow_arr__contract_category %}
This is mapped from the crediting_value_rule provided therefore it will be blank for any overwrites. Options here are 'eor', 'gp', 'contractor', 'shield', 'organization'
{% enddocs %}

{% docs rpt_sales_audit_flow_arr__crediting_month %}
Provided by the raw table for all additions. It will be blank for any overwrites. Gives the month the credit is due
{% enddocs %}

{% docs rpt_sales_audit_flow_arr__credit_at %}
Calculated as the last day of the crediting month. Only completed for all additions. It will be blank for any overwrites
{% enddocs %}

{% docs rpt_sales_audit_flow_arr__crediting_status %}
Provided by the raw table for all additions and for overwrites where the status is adjusted. This can be 'New' or 'Expansion' and tells us if the credit was due (invoice paid) within the org's crediting window or not
{% enddocs %}

{% docs rpt_sales_audit_flow_arr__is_primary_territory %}
Calculated in the code for all additions data. It takes the salesforce field ae_territory_designation to return a boolean of if this account is primary territory or not. It's needed as reps can 'babysit' other territories but they wont be compensated for these
{% enddocs %}

{% docs rpt_sales_audit_flow_arr__credited_owner_manager %}
The Salesforce user id of the credit owner manager. It is brought in via credited_owner_email so it is present for for any additions as well as any overwrites where the email is changed 
{% enddocs %}

{% docs rpt_sales_audit_flow_arr__credited_owner_name %}
The name from salesforce of the credit owner . It is brought in via credited_owner_email so it is present for for any additions as well as any overwrites where the email is changed 
{% enddocs %}

{% docs rpt_sales_audit_flow_arr__is_audit_override %}
True for all records in this table
{% enddocs %}
