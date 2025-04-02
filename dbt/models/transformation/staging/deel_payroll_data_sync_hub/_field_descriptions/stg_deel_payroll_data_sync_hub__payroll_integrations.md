# stg_deel_payroll_data_sync_hub__payroll_integrations

{% docs stg_deel_payroll_data_sync_hub__payroll_integrations__integration_maturity_id %}
Foreign key for the integration_maturities table
{% enddocs %}

{% docs stg_deel_payroll_data_sync_hub__payroll_integrations__integration_owner_id %}
Foreign key for the integration_owners table
{% enddocs %}

{% docs stg_deel_payroll_data_sync_hub__payroll_integrations__payroll_integration_id %}
Table PK
{% enddocs %}

{% docs stg_deel_payroll_data_sync_hub__payroll_integrations__country_code %}
ISO 3166-1 alpha-2 country code, FK for common.countries
{% enddocs %}

{% docs stg_deel_payroll_data_sync_hub__payroll_integrations__has_self_serve_mapping %}
Whether the integration is mapped and managed by engineering or self-serve
{% enddocs %}

{% docs stg_deel_payroll_data_sync_hub__payroll_integrations__vendor %}
Linked payroll provider name
{% enddocs %}

{% docs stg_deel_payroll_data_sync_hub__payroll_integrations__created_at %}
Date and time of the creation
{% enddocs %}

{% docs stg_deel_payroll_data_sync_hub__payroll_integrations__updated_at %}
Date and time of the last update
{% enddocs %}
