 # fact_background_checks

{% docs fact_background_checks__applicant_id %}
"Related profile id for background check applicant"
{% enddocs %}

{% docs fact_background_checks__background_check_account_id %}
"TBD"
{% enddocs %}

{% docs fact_background_checks__background_check_id %}
"Id for each record"
{% enddocs %}

{% docs fact_background_checks__contract_id %}
"Numerical contract D from Deel platform"
{% enddocs %}

{% docs fact_background_checks__contract_oid %}
"Hashed ID for the contract, used on Deel Platform."
{% enddocs %}

{% docs fact_background_checks__invoicing_legal_entity_id %}
"id for the requesting legal entity"
{% enddocs %}

{% docs fact_background_checks__organization_id %}
"Related id to organization table"
{% enddocs %}

{% docs fact_background_checks__application_url %}
"Url to background check"
{% enddocs %}

{% docs fact_background_checks__candidate_country %}
"the candidates country"
{% enddocs %}

{% docs fact_background_checks__is_standalone %}
"boolean for whether the bgc has a contract or not"
{% enddocs %}

{% docs fact_background_checks__requested_check %}
"what type of check will be performed"
{% enddocs %}

{% docs fact_background_checks__status %}
"Current contract status. One of the following values: 

| status                            | definition                                       |
|-----------------------------------|--------------------------------------------------|
| new                               |                                                  |
| under_review                      |                                                  |
| waiting_for_employee_contract     |                                                  |
| waiting_for_client_sign           |                                                  |
| waiting_for_contractor_sign       |                                                  |
| waiting_for_eor_sign              |                                                  |
| waiting_for_employee_sign         |                                                  |
| processing_payment                |                                                  |
| awaiting_deposit_paymen           |                                                  |
| in_progress                       |                                                  |
| rejected                          |                                                  |
| waiting_for_client_payment        |                                                  |
| user_cancelled                    |                                                  |
| cancelled                         |                                                  |
| completed                         |                                                  |"
{% enddocs %}

{% docs fact_background_checks__time_since_contract_creation %}
"how long it takes from the contract creation date to the bgc creation date"
{% enddocs %}

{% docs fact_background_checks__contract_created_at %}
"timestamp for contract creation"
{% enddocs %}

{% docs fact_background_checks__created_at %}
"timestamp for bgc creation"
{% enddocs %}

{% docs fact_background_checks__updated_at %}
"timestamp for bgc last update"
{% enddocs %}
