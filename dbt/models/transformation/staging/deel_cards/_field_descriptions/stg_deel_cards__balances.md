# stg_deel_cards__balances

{% docs stg_deel_cards__balances__card_balance_id %}
Primary key
{% enddocs %}

{% docs stg_deel_cards__balances__card_user_id %}
Id of user, references deelcards.users.id
{% enddocs %}

{% docs stg_deel_cards__balances__holder %}
Provider where the user has the balance
{% enddocs %}

{% docs stg_deel_cards__balances__balance %}
Wallet balance of the user
{% enddocs %}

{% docs stg_deel_cards__balances___fivetran_deleted %}
Whether or not the record has been deleted according to Fivetran
{% enddocs %}

{% docs stg_deel_cards__balances__created_at %}
When the balance record was created
{% enddocs %}

{% docs stg_deel_cards__balances__updated_at %}
When the balance record was last updated
{% enddocs %}

{% docs stg_deel_cards__balances__deleted_at %}
When the balance record was deleted
{% enddocs %}

{% docs stg_deel_cards__balances___fivetran_synced %}
When the record was synced in Fivetran
{% enddocs %}
