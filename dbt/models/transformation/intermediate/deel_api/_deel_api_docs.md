# int_datadog_external_api_logs

{% docs int_datadog_external_api_logs %}
**Data Owner**: Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID**: C05BE04PLTF  
**Dev Owner**: Dmytro Soliannyk, API  
**Model description**: This table returns Deel API logs from Datadog.
{% enddocs %}

{% docs int_datadog_external_api_logs__worker_id %}
ID of the worker (employee) associated with the API request.
{% enddocs %}

{% docs int_datadog_external_api_logs__hris_profile_id %}
ID of the HRIS profile, referencing to `id` or `oid` in the `deel_public.hris_profiles` table.
{% enddocs %}

{% docs int_datadog_external_api_logs__is_contract_created %}
Flag whether a contract is created via Deel API.
{% enddocs %}

{% docs int_datadog_external_api_logs__is_contract_terminated %}
Flag whether a contract is terminated via Deel API.
{% enddocs %}