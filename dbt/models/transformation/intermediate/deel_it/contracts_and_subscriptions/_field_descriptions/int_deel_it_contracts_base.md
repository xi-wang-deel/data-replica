# int_deel_it_contracts_base

{% docs int_deel_it_contracts_base__contract_id %}
Unique identifier for the contract. Primary key linking to contract-specific tables (rental, management, purchase).
{% enddocs %}

{% docs int_deel_it_contracts_base__organization_id %}
Organization identifier that owns this contract. Links to organization details and status.
{% enddocs %}

{% docs int_deel_it_contracts_base__contract_type %}
Type of contract: 'rental' (equipment rental), 'management' (IT management services), 'purchase' (equipment purchase). Determines which contract-specific table contains the details.
{% enddocs %}

{% docs int_deel_it_contracts_base__main_item_id %}
Primary item identifier associated with this contract. Links to item details and assigned user.
{% enddocs %}

{% docs int_deel_it_contracts_base__rental_term %}
Rental term duration in months. Only applicable for rental contracts, null for other contract types.
{% enddocs %}

{% docs int_deel_it_contracts_base__created_at %}
Timestamp when the contract was created in the system.
{% enddocs %}

{% docs int_deel_it_contracts_base__created_date %}
Date when the contract was created (date portion of created_at).
{% enddocs %}

{% docs int_deel_it_contracts_base__organization_name %}
Name of the organization that owns this contract.
{% enddocs %}

{% docs int_deel_it_contracts_base__organization_status %}
Current operational status of the organization. Values: 'active' (operating normally), 'inactive' (temporarily disabled), 'suspended' (administrative hold), 'archived' (permanently closed), 'trial' (trial period), 'archived_trial' (trial that was archived). Affects contract validity and billing.
{% enddocs %}

{% docs int_deel_it_contracts_base__current_user_id %}
Unique identifier for the current user assigned to the main item of this contract.
{% enddocs %}

{% docs int_deel_it_contracts_base__deel_organization_id %}
Deel organization ID mapped from Hofy organization ID for cross-system integration.
{% enddocs %}
