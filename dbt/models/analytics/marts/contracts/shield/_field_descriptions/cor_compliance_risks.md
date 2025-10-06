# cor_compliance_risks

{% docs cor_compliance_risks__job_title %}
Coalesce of job_title_name, job_title_clean and job_title_clean_grouped fields to get all possible job titles.
{% enddocs %}

{% docs cor_compliance_risks__is_in_risk_category_1 %}
This risk category is true if the cor contract has a COR eligibility assessment. (record exists)
{% enddocs %}

{% docs cor_compliance_risks__is_in_risk_category_2 %}
This risk category is true if worker tax residency country is the same as client legal entity country
{% enddocs %}

{% docs cor_compliance_risks__is_in_risk_category_3 %}
This risk category is true if any of below is true:
1. Job title / Seniority level is one of Prohibited Seniorities (level 4 and above)
2. Job title is one of Excluded Proffessions (eg. Doctor, laborer etc.)
3. Organization Industry is one of Porhibited industries (eg. crypto, gambling etc.)
{% enddocs %}

{% docs cor_compliance_risks__is_in_risk_category_4 %}
This risk category is true if worker tax residency country is in an extreme risk Country (eg. AF, CD)
{% enddocs %}

{% docs cor_compliance_risks__is_worker_in_us %}
True if the worker tax residency is in the US
{% enddocs %}

{% docs cor_compliance_risks__is_contract_older_than_one_year %}
True if contract is older than one year of length since activation.
{% enddocs %}

{% docs cor_compliance_risks__is_tax_residency_equal_to_any_client_entity_country %}
True if the worker tax residency country is the same as any of the client's legal entities. Client can have multiple entities.
{% enddocs %}

{% docs cor_compliance_risks__has_fully_submitted_compliance_docs %}
True if the worker that has submitted all necessary compliance docs for COR (there are 3 of them).
{% enddocs %}

{% docs cor_compliance_risks__has_client_le_with_local_payment %}
True if COR contract is on local collection. COR contracts associated with client legal entity which the local payment is enabled.
{% enddocs %}