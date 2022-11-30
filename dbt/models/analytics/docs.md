
{% docs contract_status %}

Contracts can be one of the following statuses:

| status                        | description                                |
|-------------------------------|--------------------------------------------|
| in_progress                   | Contract is in progress                    |
| waiting_for_employee_contract | Contract is waiting for employee contract  |
| awaiting_deposit_payment      | Contract is awaiting deposit payment       |
| completed                     | Contract is completed                      |
| waiting_for_client_payment    | Contract is waiting for client payment     |
| new                           | Contract is new                            |
| under_review                  | Contract is under review                   |
| processing_payment            | Contract is processing payment             |
| user_cancelled                | Contract has been cancelled by the user    |
| rejected                      | Contract has been rejected                 |
| waiting_for_eor_sign          | Contract is waiting for EOR signature      |
| waiting_for_contractor_sign   | Contract is waiting for contractor sign    |
| waiting_for_employee_sign     | Contract is waiting for employee signature |
| onboarding                    | Contract is onboarding                     |
| waiting_for_client_sign       | Contract is waiting for client signature   |

{% enddocs %}

{% docs contract_type_group %}

Contract type groups can be one of the following statuses:

| status    | description                        |
|-----------|------------------------------------|
| eor       | Contract is EOR contract           |
| milestone | Contract is milestone contract     |
| fixed     | Contract is fixed contract         |
| payg      | Contract is pay-as-you-go contract |
| other     | Contract is other type of contract |


{% enddocs %}

{% docs new_or_renewal_payment %}

Contract new_or_renewal_payment can be one of the following statuses:

| status     | description                                 |
|------------|---------------------------------------------|
| no_payment | Contract has not reached first payment date |
| new        | Contract has been paid once                 |
| renewal    | Contract has been paid more than once       |


{% enddocs %}

{% docs revenue_stream %}
Name of a given revenue stream - every single revenue stream has it's own name. Examples: advanceFee, deelShield, saasFees
{% enddocs %}

{% docs revenue_category %}
Revenue name groped into categories, for example, eor_revenue + eor_revenue_grid = EOR
{% enddocs %}

{% docs bod_revenue_category %}
High level revenue category, only for the BoD purposes
{% enddocs %}

{% docs revenue_type %}
Indicates if revenue is recognised on the individual or company level
{% enddocs %}

{% docs transaction_id %}
Technical ID representing transaction ID from fact_transactions table
{% enddocs %}

{% docs invoice_id %}
Technical ID representing invoice ID from fact_invoices table
{% enddocs %}

{% docs contract_id %}
Technical ID representing contract ID (numerical value) from fact_contracts table
{% enddocs %}

{% docs contract_oid %}
Technical OID representing contract OID (text value) from fact_contracts table
{% enddocs %}

{% docs invoice_created_at %}
The date when invoice was created
{% enddocs %}

{% docs invoice_issued_at %}
The date when invoice was issued
{% enddocs %}

{% docs invoice_paid_at %}
The date when client clicked paid in our app. It's not the moment we get money!
{% enddocs %}

{% docs client_name %}
The name of the client (first name + last name)
{% enddocs %}

{% docs client_email %}
Email of the client
{% enddocs %}

{% docs client_country %}
Email of the client
{% enddocs %}


{% docs job_title %}
Contractor / employee job title, for example: Trader / Software Engineer
{% enddocs %}

{% docs employee_legal_name %}
Employee name given on the contract (usually first + last name)
{% enddocs %}

{% docs employee_email %}
Employee email address
{% enddocs %}

{% docs employment_type %}

{% enddocs %}

{% docs employment_country %}

{% enddocs %}

{% docs invoice_currency %}

{% enddocs %}

{% docs contract_currency %}

{% enddocs %}

{% docs fx_rate %}

{% enddocs %}

{% docs health_benefit_usd %}

{% enddocs %}

{% docs health_fee_usd %}

{% enddocs %}

{% docs pension_fee_usd %}

{% enddocs %}

{% docs total_eor_grid_revenue %}

{% enddocs %}

{% docs card_transaction_id %}
{% enddocs %}

{% docs card_id %}
{% enddocs %}

{% docs parent_invoice_id %}
{% enddocs %}

{% docs withdrawal_id %}
{% enddocs %}

{% docs advance_id %}
{% enddocs %}

{% docs profile_id %}
{% enddocs %}

{% docs revenue_stream_id %}
{% enddocs %}

{% docs revenue_date %}
{% enddocs %}

{% docs invoice_amount %}
{% enddocs %}

{% docs management_fee %}
{% enddocs %}

{% docs management_fee_usd %}
{% enddocs %}

{% docs eor_country %}
{% enddocs %}

{% docs eor_type %}
{% enddocs %}

{% docs eor_email %}
{% enddocs %}

{% docs eor_name %}
{% enddocs %}

{% docs eor_management_commission %}
{% enddocs %}

{% docs mobility_revenue %}
{% enddocs %}

{% docs mobility_revenue_usd %}
{% enddocs %}

{% docs adjustments %}
{% enddocs %}

{% docs adjustments_usd %}
{% enddocs %}

{% docs invoice_status %}
{% enddocs %}

{% docs revenue_amount %}
{% enddocs %}

{% docs revenue_amount_usd %}
{% enddocs %}

{% docs fee_type %}
{% enddocs %}

{% docs eor_contract_id %}
{% enddocs %}

{% docs team_id %}
{% enddocs %}

{% docs organization_id %}
{% enddocs %}

{% docs client_profile_id %}
{% enddocs %}

{% docs contractor_profile_id %}
{% enddocs %}

{% docs pricing_amount %}
{% enddocs %}

{% docs service_fee %}
{% enddocs %}

{% docs team_fee_percent %}
{% enddocs %}

{% docs is_shielded %}
{% enddocs %}

{% docs reason_for_trial %}
{% enddocs %}

{% docs trial_end_at %}
{% enddocs %}

{% docs pricing_group %}
{% enddocs %}

{% docs pricing_type %}
{% enddocs %}

{% docs valid_from %}
{% enddocs %}

{% docs lp_user_id %}
{% enddocs %}

{% docs lp_product_event_id %}
{% enddocs %}

{% docs hs_contact_id_lp %}
{% enddocs %}

{% docs hs_salesforceleadid_lp %}
{% enddocs %}

{% docs comment_id_lp %}
{% enddocs %}

{% docs user_id_lp %}
{% enddocs %}

{% docs questionnaire_id_lp %}
{% enddocs %}

{% docs case_id_lp %}
{% enddocs %}

{% docs gdrive_url_id_lp %}
{% enddocs %}

{% docs question_id_lp %}
{% enddocs %}

{% docs answer_id_lp %}
{% enddocs %}