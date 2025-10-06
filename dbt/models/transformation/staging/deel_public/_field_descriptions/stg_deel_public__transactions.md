# stg_deel_public__transactions

{% docs stg_deel_public__transactions__transaction_id %}
PRimary key
{% enddocs %}

{% docs stg_deel_public__transactions__profile_id %}
References public.profile.id
{% enddocs %}

{% docs stg_deel_public__transactions__contract_id %}
References public.contract.id
{% enddocs %}

{% docs stg_deel_public__transactions__advance_id %}
References public.advances.id
{% enddocs %}

{% docs stg_deel_public__transactions__item_id %}
optional id of any entity related to transaction Invoice->id | Profile->id | uuid
{% enddocs %}

{% docs stg_deel_public__transactions__deel_card_tx_id %}
transaction id from deel cards DB
{% enddocs %}

{% docs stg_deel_public__transactions__repayment_id %}
References public.repayments.id
{% enddocs %}

{% docs stg_deel_public__transactions__transaction_type %}
pay in or pay out type of transaction
{% enddocs %}

{% docs stg_deel_public__transactions__currency %}
currency of transaction
{% enddocs %}

{% docs stg_deel_public__transactions__pending %}
true if this transaction is still pending and was not completed yet
{% enddocs %}

{% docs stg_deel_public__transactions__amount %}
amount in USD
{% enddocs %}

{% docs stg_deel_public__transactions__completed_at %}
Timestamp when transaction is completed
{% enddocs %}

{% docs stg_deel_public__transactions__created_at %}
Timestamp when the transaction record was created
{% enddocs %}

{% docs stg_deel_public__transactions__updated_at %}
Timestamp when the transaction record was last updated 
{% enddocs %}

{% docs stg_deel_public__transactions__deleted_at %}
Timestamp when the transaction record was soft-deleted
{% enddocs %}

{% docs stg_deel_public__transactions___fivetran_synced %}
Timestamp when the record was synced via Fivetran
{% enddocs %}

{% docs stg_deel_public__transactions___public_id %}
Public ID
{% enddocs %}