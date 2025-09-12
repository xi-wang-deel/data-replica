 # dim_mobility_revenue_breakdown

{% docs dim_mobility_revenue_breakdown__unique_key %}
Surrogate key used as unique key made by transaction_id, invoice_id
{% enddocs %}

{% docs dim_mobility_revenue_breakdown__case_id %}
Unique ID for the record
{% enddocs %}

{% docs dim_mobility_revenue_breakdown__invoice_id %}
Identifier of the payment statement/parent invoice that is the source of this revenue.
{% enddocs %}

{% docs dim_mobility_revenue_breakdown__mobility_solutions_consultant_id %}

{% enddocs %}

{% docs dim_mobility_revenue_breakdown__revenue_stream_id %}
Identifier of a revenue stream.
{% enddocs %}

{% docs dim_mobility_revenue_breakdown__applicant_type %}
profile type of the applicant
{% enddocs %}

{% docs dim_mobility_revenue_breakdown__case_status %}
Status of the case ID.
{% enddocs %}

{% docs dim_mobility_revenue_breakdown__case_type_name %}
Name of the case type
{% enddocs %}

{% docs dim_mobility_revenue_breakdown__contract_type %}
Type of contract (pay-as-you-go tasks, time-based, etc.). This type includes all types of contracts (agreements, MSAs, etc.) that exist in the contract table.
{% enddocs %}

{% docs dim_mobility_revenue_breakdown__contract_type_main %}
Main contract type:
1. IC: Pay-as-you-go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO
6. CMOD
{% enddocs %}

{% docs dim_mobility_revenue_breakdown__country %}
Country of the case/contract
{% enddocs %}

{% docs dim_mobility_revenue_breakdown__deel_region %}
Deel region for the case country
{% enddocs %}

{% docs dim_mobility_revenue_breakdown__has_previous_case %}
boolean for the case having a case created previously
{% enddocs %}

{% docs dim_mobility_revenue_breakdown__is_application_case %}
boolean for the case being part of a visa application process
{% enddocs %}

{% docs dim_mobility_revenue_breakdown__is_case_completed %}

{% enddocs %}

{% docs dim_mobility_revenue_breakdown__is_revenue_without_contract %}
Indicates whether the revenue is associated with a contract. Derived as `true` if `contract_id` is null, otherwise `false`.
{% enddocs %}

{% docs dim_mobility_revenue_breakdown__is_top_10_country %}
Is the country in the top 10 in terms of revenue volume in the past 6 months
{% enddocs %}

{% docs dim_mobility_revenue_breakdown__is_top_10_visa_type %}
Is the visa type in the top 10 in terms of revenue volume in the past 6 months
{% enddocs %}

{% docs dim_mobility_revenue_breakdown__mobility_solutions_consultant %}

{% enddocs %}

{% docs dim_mobility_revenue_breakdown__standalone_eor_revenue %}
Indicates whether the revenue is standalone or associated with an EOR (Employer of Record). Derived as:
- `eor` if `case_type_name` contains "eor" or `contract_type_main` is "eor".
- `standalone` otherwise.
{% enddocs %}

{% docs dim_mobility_revenue_breakdown__visa_type %}
Type of the visa mobility.
{% enddocs %}

