# stg_deel_mobility__immigration_wallets

{% docs stg_deel_mobility__immigration_wallets__immigration_wallet_id %}
Unique ID for the record
{% enddocs %}

{% docs stg_deel_mobility__immigration_wallets__latest_version_id %}
Id for the latest versions of the wallet, foreign key to wallet versions table
{% enddocs %}

{% docs stg_deel_mobility__immigration_wallets__version %}
What number version is the current document
{% enddocs %}

{% docs stg_deel_mobility__immigration_wallets__created_at %}
timestamp for record creation
{% enddocs %}

{% docs stg_deel_mobility__immigration_wallets__updated_at %}
timestamp for record last update
{% enddocs %}

{% docs stg_deel_mobility__immigration_wallets___fivetran_synced %}
""
{% enddocs %}

{% docs stg_deel_mobility__immigration_wallets__contract_oid %}
The Deel contract oid of the wallet document. If case_id is available in the wallet version, its contract should be considered the source of truth, when no case exists, this is the contract for the document.
{% enddocs %}