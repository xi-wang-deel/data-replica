
# int_employment_terms

{% docs int_employment_terms__client_legal_entity_id %}
Client legal entity ID. Reference to legal entity model
{% enddocs %}

{% docs int_employment_terms__contract_oid %}
Hashed ID for the contract, used on Deel Platform
{% enddocs %}

{% docs int_employment_terms__contract_id %}
Reference to contract model
{% enddocs %}

{% docs int_employment_terms__employment_terms_id %}
Reference to employment.employment_terms data source
{% enddocs %}

{% docs int_employment_terms__hris_employment_id %}
Reference to the public.hris_employment data source. All records except the missing contracts, is_missing_contracts = TRUE, have a hris_employment_id 
{% enddocs %}

{% docs int_employment_terms__hris_profile_id %}
Reference to profile on public.hris_profiles table data source
{% enddocs %}

{% docs int_employment_terms__team_id %}
Team ID
{% enddocs %}

{% docs int_employment_terms__compensation_currency %}
Currency chosen by the contract in the term of employment to receive the money
{% enddocs %}

{% docs int_employment_terms__work_statement_id %}
Reference to public.workStatements data source
{% enddocs %}

{% docs int_employment_terms__annualized_compensation_estimated %}
Estimated annual gross compensation, based on compensation and salary scale. For conversion, a year has approximately 52,143 weeks, 12 months and 260 working days. Value in contract payment currency. It is null for HOURLY scale (except for ongoing_time_based IC contract type and hourly EOR) and CUSTOM compensation scale 
{% enddocs %}

{% docs int_employment_terms__payment_cycle_scale %}
Frequency of compensation payments
{% enddocs %}

{% docs int_employment_terms__annualized_compensation_estimated_usd %}
The estimated annual gross compensation in USD. The FX rate used for conversion is the most recent value (current_date). Value in contract payment currency. It is null for HOURLY scale (except for ongoing_time_based IC contract type and hourly EOR) and CUSTOM compensation scale
{% enddocs %}

{% docs int_employment_terms__compensation_rate %}
The compensation rate (gross value) in contract payment currency
{% enddocs %}

{% docs int_employment_terms__compensation_rate_usd %}
The compensation rate (gross value) in USD. The FX rate used for conversion is the most recent value (current_date)
{% enddocs %}

{% docs int_employment_terms__contract_status %}
Contract status from contract model
{% enddocs %}

{% docs int_employment_terms__compensation_scale %}
Contract compensation scale
{% enddocs %}

{% docs int_employment_terms__contract_type %}
Type of contract (payg tasks, time based, etc.) from contract model
{% enddocs %}

{% docs int_employment_terms__contract_type_main %}
Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO
{% enddocs %}

{% docs int_employment_terms__country %}
Contract country
{% enddocs %}

{% docs int_employment_terms__employment_term_status %}
The status of the employment contract. Active means the records refers to the most current employment term, even for an inactive contract
{% enddocs %}

{% docs int_employment_terms__hiring_status %}
Employment hiring status from public.hris_employments data source
{% enddocs %}

{% docs int_employment_terms__is_active_employment_term %}
TRUE if the employment term is ACTIVE
{% enddocs %}

{% docs int_employment_terms__is_hourly_compensation %}
TRUE if the compensation scale is HOURLY
{% enddocs %}

{% docs int_employment_terms__is_missing_contract %}
TRUE if the contract is missing in public.hris_employments data source (source of the active employment term records)
{% enddocs %}

{% docs int_employment_terms__is_primary %}
Indicates if the employment is the primary one
{% enddocs %}

{% docs int_employment_terms__job_title %}
Employment job title
{% enddocs %}

{% docs int_employment_terms__job_title_group %}
Grouping of the job title family for ai team
{% enddocs %}

{% docs int_employment_terms__name %}
Employment name 
{% enddocs %}

{% docs int_employment_terms__state %}
Country state (location) of the contract
{% enddocs %}

{% docs int_employment_terms__unique_key %}
Table PK
{% enddocs %}

{% docs int_employment_terms__employment_term_effective_date %}
The first date on which the employment contract takes effect. It is null for HRIS contract type and missing contracts
{% enddocs %}

{% docs int_employment_terms__end_date %}
Date when the employment ends. In case of missing the end date, the expected end date will be stored
{% enddocs %}

{% docs int_employment_terms__start_date %}
Date when the employment starts
{% enddocs %}

{% docs int_employment_terms__expected_end_date %}
Date when the employment is expected to end
{% enddocs %}

{% docs int_employment_terms__actual_end_date %}
Date when the employment ends
{% enddocs %}

{% docs int_employment_terms__scope %}
Employment scope
{% enddocs %}

{% docs int_employment_terms__annualized_earnings %}
It is the annualized amount, in local currency, for the contract's earnings based in the paid invoices 
for the last three months from the last paid invoice.
{% enddocs %}

{% docs int_employment_terms__annualized_earnings_usd %}
It is the annualized amount, in USD, for the contract's earnings based in the paid invoices 
for the last three months from the last paid invoice. The field is pulled from invoice model already in USD (amount_usd)
{% enddocs %}
