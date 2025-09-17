# int_organization_salesforce

{% docs int_organization_salesforce__account_owner_region %}
The region (region_c) currently assigned to the account_owner of the organization / account. This is pulled from the Salesforce User source.
{% enddocs %}

{% docs int_organization_salesforce__account_owner_sub_region %}
The sub_region (sub_region_c) currently assigned to the account_owner of the organization / account. This is pulled from the Salesforce User source.
{% enddocs %}

{% docs int_organization_salesforce__account_owner_segment %}
The segment (segment_c) currently assigned to the account_owner of the organization / account. This is pulled from the Salesforce User source.
{% enddocs %}

{% docs int_organization_salesforce__account_owner_sub_segment %}
Indicates the specific subcategory within the broader sales segment that the user is supporting (e.g., SMB I, SMB II, MM, ENT).
{% enddocs %}

{% docs int_organization_salesforce__sdr_owner %}
The name of the currently assigned SDR to the account. Name is pulled from the Salesforce User source based on the SDR id in Account source.
{% enddocs %}

{% docs int_organization_salesforce__sdr_owner_email %}
The email of the currently assigned SDR to the account. Name is pulled from the Salesforce User source based on the SDR id in Account source.
{% enddocs %}

{% docs int_organization_salesforce__company_size_segment %}
Company size data coming from Salesforce, based on the following criteria:
* company_size = `1-50`, use `1. Lower SMB: 1-50`
* company_size in (`51-200`, `SMB`), use `2. Upper SMB: 51-200`
* company_size in (`201-2000`, `MM`), use `3. MM: 201-2000`
* company_size in (`2000+`, `ENT`), use `4. Ent: 2000+`
* otherwise `No SF Data`

{% enddocs %}

{% docs int_organization_salesforce__account_access_email_chain %}
Email chain for account access management
{% enddocs %}

{% docs int_organization_salesforce__csm_management_email_chain %}
Email chain for CSM management
{% enddocs %}

{% docs int_organization_salesforce__account_owner_management_email_chain %}
Email chain for account owner management
{% enddocs %}
