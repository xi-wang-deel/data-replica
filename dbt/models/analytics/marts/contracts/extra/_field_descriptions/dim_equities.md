# dim_equities

{% docs dim_equities__primary_contract_type %}
The contract type of the primary contract. Primary contract is defined as the contract with the latest activation date
if there are multiple active contracts that belong to the same hris_profile.
{% enddocs %}

{% docs dim_equities__primary_contract_id %}
Id of the primary contract. Primary contract is defined as the contract with the latest activation date
if there are multiple active contracts that belong to the same hris_profile.
{% enddocs %}

{% docs dim_equities__primary_contract_activated_at %}
Activation date of the primary contract. Primary contract is defined as the contract with the latest activation date
if there are multiple active contracts that belong to the same hris_profile.
{% enddocs %}

{% docs dim_equities__is_equity_grant_given_before_contract_activation %}
True if the equity grant was created before any contract got activated for that hris profile.
{% enddocs %}

{% docs dim_equities__has_hris_profile_no_active_contract %}
True if the hris profile that belongs the equity has no active contract at the moment. 
{% enddocs %}
