# fact_worker_contract_daily_source

{% docs fact_worker_contract_daily_source__unique_key %}
Primary key for the table, combining date and contract_id to create a unique daily record for each contract
{% enddocs %}

{% docs fact_worker_contract_daily_source__date %}
Date of the worker contract snapshot
{% enddocs %}

{% docs fact_worker_contract_daily_source__contract_id %}
Unique identifier for a worker contract on Deel
{% enddocs %}

{% docs fact_worker_contract_daily_source__deel_people_id %}
Foreign key to the worker's profile in the Deel system
{% enddocs %}

{% docs fact_worker_contract_daily_source__organization_id %}
Foreign key to the organization that the worker is contracted with
{% enddocs %}

{% docs fact_worker_contract_daily_source__client_legal_entity_id %}
Foreign key to the legal entity associated with the worker's contract
{% enddocs %}

{% docs fact_worker_contract_daily_source__group_id %}
Foreign key to the team or group the worker belongs to
{% enddocs %}

{% docs fact_worker_contract_daily_source__job_title %}
Worker's job title as specified in their employment terms
{% enddocs %}

{% docs fact_worker_contract_daily_source__compensation_currency %}
Currency code in which the worker is compensated
{% enddocs %}

{% docs fact_worker_contract_daily_source__compensation_scale %}
Time scale of the worker's compensation (e.g., hourly, monthly, annually)
{% enddocs %}

{% docs fact_worker_contract_daily_source__compensation_rate %}
Rate of compensation in the worker's local currency
{% enddocs %}

{% docs fact_worker_contract_daily_source__compensation_rate_usd %}
Rate of compensation converted to USD
{% enddocs %}

{% docs fact_worker_contract_daily_source__is_on_deel %}
Boolean indicating if the worker is actively on Deel on this date
{% enddocs %}

{% docs fact_worker_contract_daily_source__is_first_work_date %}
Boolean indicating if this date is the worker's first day of work
{% enddocs %}

{% docs fact_worker_contract_daily_source__is_expected_end_date %}
Boolean indicating if this date is the worker's expected end date
{% enddocs %}

{% docs fact_worker_contract_daily_source__is_actual_end_date %}
Boolean indicating if this date is the worker's actual end date
{% enddocs %}

{% docs fact_worker_contract_daily_source__is_end_date %}
Boolean indicating if this date is the worker's contract end date
{% enddocs %}

{% docs fact_worker_contract_daily_source__was_granted_equity_on_date %}
Boolean indicating if the worker was granted equity on this date
{% enddocs %}

{% docs fact_worker_contract_daily_source__has_active_immigration_case_on_date %}
Boolean indicating if the worker has an active immigration case on this date
{% enddocs %}

{% docs fact_worker_contract_daily_source__has_valid_immigration_document_on_date %}
Boolean indicating if the worker has a valid immigration document on this date
{% enddocs %}

{% docs fact_worker_contract_daily_source__gross_worker_pay_usd %}
Total gross compensation paid to the worker on this date in USD
{% enddocs %}

{% docs fact_worker_contract_daily_source__has_active_benefit %}
Boolean indicating if the worker has one or more active benefits on this date
{% enddocs %}
