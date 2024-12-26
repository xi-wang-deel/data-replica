# stg_deel_public__legal_entity_credit_scores

{% docs stg_deel_public__legal_entity_credit_scores__insurance_buyer_id %}
This is the number we will use to identify the client for insurance purposes
{% enddocs %}

{% docs stg_deel_public__legal_entity_credit_scores__legal_entity_id %}
Reference to the legal_entity entity
{% enddocs %}

{% docs stg_deel_public__legal_entity_credit_scores__legal_entity_score_id %}
legal_entity_credit_scores table pk
{% enddocs %}

{% docs stg_deel_public__legal_entity_credit_scores__credit_limit %}
The limit of credit they can get from Deel
{% enddocs %}

{% docs stg_deel_public__legal_entity_credit_scores__credit_limit_currency %}
The credit limit currency
{% enddocs %}

{% docs stg_deel_public__legal_entity_credit_scores__credit_score %}
The current client score
{% enddocs %}

{% docs stg_deel_public__legal_entity_credit_scores__insurance_amount %}
Amount covered by insurance
{% enddocs %}

{% docs stg_deel_public__legal_entity_credit_scores__created_at %}
Creation date for legal entity credit score record 
{% enddocs %}

{% docs stg_deel_public__legal_entity_credit_scores__updated_at %}
Last time when the legal entity credit score record was updated
{% enddocs %}

# EOR Contract Job Scope Update Overview

{% docs stg_deel_public__eor_contract_job_scope_update_overview__job_scope_update_id %}
Unique key
{% enddocs %}

{% docs stg_deel_public__eor_contract_job_scope_update_overview__job_scope_update_oid %}
Unique key formatted as OID
{% enddocs %}

{% docs stg_deel_public__eor_contract_job_scope_update_overview__eor_contract_id %}
EOR Contract ID for which the job title/scope were changed
{% enddocs %}

{% docs stg_deel_public__eor_contract_job_scope_update_overview__edit_description %}
Description of edit
{% enddocs %}

{% docs stg_deel_public__eor_contract_job_scope_update_overview__is_auto_quote_validation_passed %}
Whether automatic quote validation was passed upon creation of the contract
{% enddocs %}

{% docs stg_deel_public__eor_contract_job_scope_update_overview__new_job_description %}
New job description after changes
{% enddocs %}

{% docs stg_deel_public__eor_contract_job_scope_update_overview__new_job_title %}
New job title after changes
{% enddocs %}

{% docs stg_deel_public__eor_contract_job_scope_update_overview__old_job_description %}
Old job description before changes
{% enddocs %}

{% docs stg_deel_public__eor_contract_job_scope_update_overview__old_job_title %}
Old job title before changes
{% enddocs %}

{% docs stg_deel_public__eor_contract_job_scope_update_overview__reason_for_edit %}
Reason for edits
{% enddocs %}

stg_deel_public__shield_contracts

{% docs deel_public_shield_contracts__contractId %}
Primary key - unique id of the contracts
{% enddocs %}

{% docs deel_public_shield_contracts__shieldAgreementDatumId %}
ID of the Shield agreement datum
{% enddocs %}

{% docs deel_public_shield_contracts__createdAt %}
Date of the contract creation
{% enddocs %}

{% docs deel_public_shield_contracts__updatedAt %}
Date of updating the contract
{% enddocs %}

{% docs deel_public_shield_contracts__shieldDepositRequiredBeforeSign %}
Boolean whether a deposit is required before signing
{% enddocs %}

{% docs deel_public_shield_contracts__is_deposit_required %}
Flag to different deposits for old and new contracts
{% enddocs %}

{% docs deel_public_shield_contracts__client_signature %}
Client's signature
{% enddocs %}

{% docs deel_public_shield_contracts__client_signed_at %}
The timestamp that the client signed the shield sow.
{% enddocs %}

{% docs deel_public_shield_contracts__client_signature_audit %}
Json with signature info
{% enddocs %}
