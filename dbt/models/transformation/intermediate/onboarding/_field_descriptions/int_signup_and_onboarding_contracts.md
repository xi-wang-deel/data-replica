

# int_signup_and_onboarding_contracts

{% docs int_signup_and_onboarding_contracts__profile_id %}
"The id associated with one of the users' profiles which can only be associated 
with a single user_id. This id is only used in the back-end of the app"
{% enddocs %}

{% docs int_signup_and_onboarding_contracts__profile_type %}
"type of the profile"
{% enddocs %}

{% docs int_signup_and_onboarding_contracts__status %}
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

{% docs int_signup_and_onboarding_contracts__client_signed_at %}
"Client signature date"
{% enddocs %}

{% docs int_signup_and_onboarding_contracts__contract_created_at %}
""
{% enddocs %}

{% docs int_signup_and_onboarding_contracts__contractor_signed_at %}
"Contractor signature date"
{% enddocs %}

{% docs int_signup_and_onboarding_contracts__effective_date %}
"Date when contract becomes effective (start date)"
{% enddocs %}

{% docs int_signup_and_onboarding_contracts__updated_at %}
"Contract update date"
{% enddocs %}
