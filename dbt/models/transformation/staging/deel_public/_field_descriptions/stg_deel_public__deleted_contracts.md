# stg_deel_public__deleted_contracts

{% docs stg_deel_public__deleted_contracts__client_legal_entity_id %}
Client legal entity ID
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__client_profile_id %}
Id that corresponds to the client profile. This is the profile where profile_type = client in profile table.
Client profiles are individuals (e.g. HR person) with an organization that have some superior rights in Deel platform. 
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__contract_id %}
Numerical contract ID from Deel platform. Unique identifier of the contract and FK to other tables.
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__contract_oid %}
Hashed ID for the contract, used on Deel Platform.Unique identifier of the contract and FK to other tables.
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__contractor_profile_id %}
Contractor profile ID. Contractor profile (although naming suggest only IC) in fact covers most of the workers types like eor, ic, peo etc.
One worker can have multiple contractor profiles at the same time.
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__creator_profile_id %}
Contract creator profile ID. FK to profile table to get the profile that created this contract.
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__custom_template_id %}
Id of the custom agreement used to create the contract
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__eor_team_id %}
EOR Team ID
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__hris_profile_id %}
Reference to profile on hris_profiles table. Most accurate way to identify a single worker.
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__job_title_id %}
Identifier of the Job Title. Note: this does not actually have a 1:1 relationship with job_title.
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__seniority_id %}
ID of the seniority level the worker is assigned in the given contract.
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__team_id %}
Id of the team that the worker belongs to. Reference to the team table.
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__template_id %}
Unique identifier of contract template used
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__admin_dash_link %}
Link to the contract in admin dashboard/platform
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__approves %}
Number of approves required
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__attachment %}
Contract attachments for ic contracts
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__client_signature %}
Client (profile_type = client) signature
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__contract_type %}
Type of contract (payg tasks, time based, etc.). This type includes all types of contracts (agreements, MSAs etc. as well) that exists in contract table.
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__contract_type_group %}
Shows the type of contract. There are 4 main contract type groupings deel has;
1. IC
    a. Pay as you go: pay_as_you_go_time_based, payg_tasks
    b. Fixed-term contract: ongoing_time_based
    c. Milestone: payg_milestones
2. EOR: eor
3. GP: global_payroll
4. HRIS: hris_direct_employee
5. PEO: peo 
6. CMOD: contractor_outside_deel (Contractors managed outside of Deel)
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__contract_type_main %}
Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO
6. CMOD
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__contractor_signature %}
Contractor signature
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__country %}
Contract country
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__country_specific_check_items_done %}
Boolean flag to identify if contract has completed country specific items. Valid for eor contracts.
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__currency %}
Payment currency of the contract
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__data %}
extra data not requiring indexing
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__days_to_start %}
Days until contract effective date
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__days_to_start_bucket %}
Distribution bucket for days until contract start date
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__description %}
Contract description
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__first_sign %}
First party to sign contract (client/contractor)
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__gender %}
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__has_required_docs %}
Shows whether the contract has required documents
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__invited_client_email %}
Client email (profile = client) when sending invitation
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__invited_contractor_email %}
Worker email when sending invitation
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__is_active_now %}
Boolean flag to identify if contract is currently active
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__is_contractor_invited %}
Boolean flag to identify if worker invitation has been sent
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__is_main_income %}
Boolean flag to identify if contract is main income of contractor.
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__job_title_name %}
Name of the job title that the worker is hired for within this contract.
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__may_have_equity %}
Boolean flag to identify if contract could have equity
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__name %}
Name given to this contract, sometimes can be the name of the worker.
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__last_name %}
Contract(or) last name
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__national_register_number %}
National ID number attached to the contract
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__note %}
Note attached to contract
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__pdf %}
Contract PDF
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__special_clause %}
Special Clauses description for ic contracts (if any)
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__state %}
Country state (location) of the contract
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__status %}

Current contract status. One of the following values: 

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
| rejected                      | Contract has been rejected                 |

{% enddocs %}

{% docs stg_deel_public__deleted_contracts__termination_notice_days %}
Amount of days for notice before termination
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__termination_notice_days_group %}
Bucket for which the contract's termination notice days fits into
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__time_to_countersign %}
Time elapsed to countersign (worker + client) contract
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__timezone %}
Contract timezone
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__who_reports %}
Flag to identify who is allowed to submit work
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__withholding_tax_percentage %}
Withholding tax rate for the contract
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__additional_information_reviewed_at %}
Date when additional information added to the contract was reviewed. Valid for eor contracts.
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__client_signed_at %}
Date when the client signed the contract.
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__completed_at %}
Date of (actual) contract completion
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__completion_date %}
Date of (estimated) contract completion
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__contractor_signed_at %}
Date when the worker signed the contract.
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__created_at %}
Contract creation timestamp
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__effective_date %}
Date when contract becomes effective (start date).
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__initial_effective_date %}
The start date when the contract was first signed
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__signed_completion_date %}
Contract completion date, signed.
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__updated_at %}
The timestamp when an information in Contract table for the given contract is updated.
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__is_paid_outside_of_deel %}
Boolean flag to indicate that contractor is paid through external payment provider
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__activated_at %}
Date when the contract got activated. Activity is defined by each product vertical for each contract type and can vary depending on the 
contract type concerned.
Activity rules:
https://docs.google.com/document/d/1mpbK6u9DGTxqLHL5Np5Wyzbp0GZrdjKyjtzgfcCLrC8/edit?tab=t.0#heading=h.ynpcb2bo2bau
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__deactivated_at %}
Date when the contract got deactivated. Deactivation is defined by each product vertical for each contract type and can vary depending on the 
contract type concerned.
Activity rules:
https://docs.google.com/document/d/1mpbK6u9DGTxqLHL5Np5Wyzbp0GZrdjKyjtzgfcCLrC8/edit?tab=t.0#heading=h.ynpcb2bo2bau
{% enddocs %}

{% docs stg_deel_public__deleted_contracts__signature_request_id %}
FK to the signatures table. This is not null when this contract has multiple client signatories requested to sign. Only valid for ic contracts.
{% enddocs %}
