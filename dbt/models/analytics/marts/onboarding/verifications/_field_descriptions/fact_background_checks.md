# fact_background_checks

{% docs fact_background_checks__applicant_id %}
Related profile id for background check applicant
{% enddocs %}

{% docs fact_background_checks__background_check_account_id %}
Unique Id for the record
{% enddocs %}

{% docs fact_background_checks__background_check_id %}
Id for each record
{% enddocs %}

{% docs fact_background_checks__check_individual_item_id %}
Unique Id for the record
{% enddocs %}

{% docs fact_background_checks__contract_id %}
Numerical contract ID from Deel platform
{% enddocs %}

{% docs fact_background_checks__contract_oid %}
Hashed ID for the contract, used on Deel Platform.
{% enddocs %}

{% docs fact_background_checks__invoicing_legal_entity_id %}
id for the requesting legal entity
{% enddocs %}

{% docs fact_background_checks__invoicing_team_id %}
id for the requesting team
{% enddocs %}

{% docs fact_background_checks__organization_id %}
Related id to organization table
{% enddocs %}

{% docs fact_background_checks__package_id %}
Unique ID for the record
{% enddocs %}

{% docs fact_background_checks__requester_id %}
Profile Id of the BGC requester
{% enddocs %}

{% docs fact_background_checks__candidate_country %}
Country code of the BGC candidate
{% enddocs %}

{% docs fact_background_checks__grouped_time_since_contract_creation %}
If the BGC was created more or less than 30 days after contract creation
{% enddocs %}

{% docs fact_background_checks__individual_item_country_code %}
Country Code of the BGC individual item
{% enddocs %}

{% docs fact_background_checks__individual_item_name %}
Name of the BGC individual item
{% enddocs %}

{% docs fact_background_checks__individual_item_price %}
Price of the BGC individual item
{% enddocs %}

{% docs fact_background_checks__individual_item_provider %}
Provider of the BGC individual item
{% enddocs %}

{% docs fact_background_checks__individual_item_third_party_name %}
Provider Name of the BGC individual item
{% enddocs %}

{% docs fact_background_checks__is_standalone %}
Does the BGC have a contract id or not
{% enddocs %}

{% docs fact_background_checks__kind %}
Is it a Package or an Individual check
{% enddocs %}

{% docs fact_background_checks__minutes_since_contract_creation %}
Minutes from contract creation to BGC request
{% enddocs %}

{% docs fact_background_checks__minutes_to_complete %}
Minuted from BGC request to completion
{% enddocs %}

{% docs fact_background_checks__package_custom_price %}
BGC Package custom price
{% enddocs %}

{% docs fact_background_checks__package_name %}
BGC Package Name
{% enddocs %}

{% docs fact_background_checks__package_provider %}
BGC Package third party provider
{% enddocs %}

{% docs fact_background_checks__requested_check %}
Type of check requested
{% enddocs %}

{% docs fact_background_checks__status %}
"Current contract status. One of the following values: 

| status                        | description                                |
|-------------------------------|--------------------------------------------|
| new                           | Contract is new                            |
| onboarding                    | Contract is onboarding                     |
| under_review                  | Contract is under review                   |
| processing_payment            | Contract is processing payment             |
| in_progress                   | Contract is in progress                    |
| awaiting_deposit_payment      | Contract is awaiting deposit payment       |
| waiting_for_employee_contract | Contract is waiting for employee contract  |
| waiting_for_client_payment    | Contract is waiting for client payment     |
| waiting_for_eor_sign          | Contract is waiting for EOR signature      |
| waiting_for_contractor_sign   | Contract is waiting for contractor sign    |
| waiting_for_employee_sign     | Contract is waiting for employee signature |
| waiting_for_client_sign       | Contract is waiting for client signature   |
| completed                     | Contract is completed                      |
| user_cancelled                | Contract has been cancelled by the user    |
| rejected                      | Contract has been rejected                 |"
{% enddocs %}

{% docs fact_background_checks__completed_at %}
"Timestamp for the BGC being completed"
{% enddocs %}

{% docs fact_background_checks__contract_created_at %}
Timestamp of contract creation
{% enddocs %}

{% docs fact_background_checks__created_at %}
Timestamp of record creation
{% enddocs %}

{% docs fact_background_checks__requested_at %}
Timestamp of the request of the record
{% enddocs %}

{% docs fact_background_checks__updated_at %}
Timestamp of record last update
{% enddocs %}
