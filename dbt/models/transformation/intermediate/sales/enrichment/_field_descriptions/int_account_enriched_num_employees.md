# int_account_enriched_num_employees
{% docs int_account_enriched_num_employees__account_id %}
Salesforce 18 digit ID for the account.
{% enddocs %}

{% docs int_account_enriched_num_employees__num_employees_enriched %}
The largest employee count from all third-party data sources.
{% enddocs %}

{% docs int_account_enriched_num_employees__segment_enriched %}
Segment classification based on the number of employees:
- **1. SMB1:** 1-50 employees
- **2. SMB2:** 51-200 employees
- **3. MM:** 201-2000 employees
- **4. Ent:** 2000+ employees
- **No data:** If no employee count is available.
{% enddocs %}

{% docs int_account_enriched_num_employees__num_employees_enriched_source %}
Name of the third party tool that is the source of information of the final enriched value.
{% enddocs %}

{% docs int_account_enriched_num_employees__num_employees_sources_list %}
List of names of the third party tools that have the same information as the final enriched value.
{% enddocs %}