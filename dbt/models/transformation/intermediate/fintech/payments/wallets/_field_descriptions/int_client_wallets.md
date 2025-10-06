 # int_client_wallets

{% docs int_client_wallets__unique_key %}
Unique Key consisting of legal_entity_id, account_type and status
{% enddocs %}

{% docs int_client_wallets__legal_entity_id %}
Foreign key referencing the LegalEntities table.
{% enddocs %}

{% docs int_client_wallets__provider_wallet_id %}
Screening provider wallet id
{% enddocs %}

{% docs int_client_wallets__has_accepted_tnc %}
terms_and_condition_accepted_at is not null ie accepted t&cs
{% enddocs %}

{% docs int_client_wallets__is_wallet_enabled %}
True if the client wallet is enabled. Enablement is done at Organization level
{% enddocs %}

{% docs int_client_wallets__provider %}
Provider name
{% enddocs %}

{% docs int_client_wallets__status %}
Status of account; action required, verification, suspended ...
{% enddocs %}

{% docs int_client_wallets__status_reason %}
Reason for the status of account if in error state; stage validation, invalid business information, business name mismatch
{% enddocs %}

{% docs int_client_wallets__tnc_accepted_at %}
Timestamp when the terms and conditions were accepted.
{% enddocs %}

{% docs int_client_wallets__created_at %}
Account created timestamp
{% enddocs %}

{% docs int_client_wallets__account_type %}
Account Type. 
BUSINESS_CONTRACTOR: Clients with Contractors
BUSINESS: US Payroll Clients
null: Clients with no wallet yet
{% enddocs %}
