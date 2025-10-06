# stg_deel_public__wallets

{% docs stg_deel_public__wallets__account_id %}
The id of the account fin-account-factory
{% enddocs %}

{% docs stg_deel_public__wallets__profile_id %}
Reference to the Profile model if for a contractor
{% enddocs %}

{% docs stg_deel_public__wallets__wallet_id %}
id of the wallet
{% enddocs %}

{% docs stg_deel_public__wallets__provider %}
The provider of the wallet
{% enddocs %}

{% docs stg_deel_public__wallets__provider_ref %}
Reference to the wallet in the provider system
{% enddocs %}

{% docs stg_deel_public__wallets__status %}
The status of the wallet
{% enddocs %}

{% docs stg_deel_public__wallets__error_reason %}
Error reason when the back-end to fin_account_factory step in wallet creation fails. Only relevant for wallets with status = NEW
{% enddocs %}

{% docs stg_deel_public__wallets__created_at %}
when wallet was created
{% enddocs %}

{% docs stg_deel_public__wallets__updated_at %}
updated at field of wallet record
{% enddocs %}

{% docs stg_deel_public__wallets__has_accepted_tnc %}
Considered to have an accepted tnc as tnc_accepted_at field is not null
{% enddocs %}

{% docs stg_deel_public__wallets__tnc_accepted_at %}
Date when the TNC was accepted
{% enddocs %}
