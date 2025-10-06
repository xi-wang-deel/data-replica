# int_netsuite_transaction_lines

{% docs int_netsuite_transaction_lines__created_by_email %}
NS employee email that created the transaction
{% enddocs %}

{% docs int_netsuite_transaction_lines__lc_amount %}
Amount for the transaction in local currency
{% enddocs %}

{% docs int_netsuite_transaction_lines__subsidiary_currency_amount %}
Amount for the transaction in subsidary currency
{% enddocs %}

{% docs int_netsuite_transaction_lines__usd_amount %}
Amount for the transaction in USD
{% enddocs %}

{% docs int_netsuite_transaction_lines__net_amount %}
Amount for the transaction in USD
{% enddocs %}

{% docs int_netsuite_transaction_lines__fx_rate %}
FX rate applied in the transaction
{% enddocs %}

{% docs int_netsuite_transaction_lines__entity_id %}
Entity id
{% enddocs %}

{% docs int_netsuite_transaction_lines__external_id_prefix %}
External id prefix - string before the ':'
{% enddocs %}

{% docs int_netsuite_transaction_lines__external_id_suffix %}
External id prefix - string after the ':' - null if no ':'
{% enddocs %}

{% docs int_netsuite_transaction_lines__lc_fx_rate %}
FX rate applied in the transaction in local currency
{% enddocs %}

{% docs int_netsuite_transaction_lines__internal_org_id %}
Profile_id from netsuite
{% enddocs %}

{% docs int_netsuite_transaction_lines__account_subsidiary_name %}
Name of the subsidiary directly assigned to the account
{% enddocs %}

{% docs int_netsuite_transaction_lines__account_subsidiary_full_name %}
Full legal name of the subsidiary directly assigned to the account
{% enddocs %}

{% docs int_netsuite_transaction_lines__transaction_subsidiary_name %}
Name of the subsidiary where the transaction was recorded
{% enddocs %}

{% docs int_netsuite_transaction_lines__transaction_subsidiary_full_name %}
Full legal name of the subsidiary where the transaction was recorded
{% enddocs %}

{% docs int_netsuite_transaction_lines__vendor_entity_name %}
Transaction line vendor entity name
{% enddocs %}

{% docs int_netsuite_transaction_lines__organization_id %}
When the external_id type is in organization , then the external id otherwise null
{% enddocs %}

{% docs int_netsuite_transaction_lines__profile_id %}
When the external_id type is in contractor, internal_contractor or vendor, then we format external id
{% enddocs %}

{% docs int_netsuite_transaction_lines__is_ns_automated_creation %}
Boolean, checks if transaction line was automated or manual
{% enddocs %}

{% docs int_netsuite_transaction_lines__unified_profile_id %}
Profile ID unified between the different type of profiles in netsuite (customer, employee, vendor...)
{% enddocs %}

{% docs int_netsuite_transaction_lines__legacy_profile_id %}
Legacy profile ID from customers
{% enddocs %}

{% docs int_netsuite_transaction_lines__customer_external_id_type %}
External ID type from customer table
{% enddocs %}

{% docs int_netsuite_transaction_lines__customer_external_id %}
External ID from customer table
{% enddocs %}

{% docs int_netsuite_transaction_lines__employee_external_id_type %}
External ID type from employee table
{% enddocs %}

{% docs int_netsuite_transaction_lines__employee_external_id %}
External ID from employee table
{% enddocs %}

{% docs int_netsuite_transaction_lines__vendor_external_id_type %}
External ID type from vendor table
{% enddocs %}

{% docs int_netsuite_transaction_lines__vendor_external_id %}
External ID from vendor table
{% enddocs %}

{% docs int_netsuite_transaction_lines__subsidiary_currency_fx_rate %}
FX rate applied in the transaction in subsidiary currency
{% enddocs %}

{% docs int_netsuite_transaction_lines__transaction_entity_name %}
Transaction entity name from vendor table
{% enddocs %}

{% docs int_netsuite_transaction_lines__approval_status_name %}
Approval status name for the transaction
{% enddocs %}

{% docs int_netsuite_transaction_lines__transaction_created_at %}
Creation timestamp of the transaction in Netsuite
{% enddocs %}

{% docs int_netsuite_transaction_lines__admin_link_invoice_id %}
Invoice ID extracted from admin link in memo field
{% enddocs %}

{% docs int_netsuite_transaction_lines__client_deposit_invoice_id %}
Invoice ID extracted from client deposit memo field
{% enddocs %}

{% docs int_netsuite_transaction_lines__transaction_line_invoice_id %}
Unified invoice ID from various sources (admin link, client deposit, custom fields)
{% enddocs %}
