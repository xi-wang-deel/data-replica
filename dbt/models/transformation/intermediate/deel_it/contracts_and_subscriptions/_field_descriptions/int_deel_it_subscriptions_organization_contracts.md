# int_deel_it_subscriptions_organization_contracts

{% docs int_deel_it_subscriptions_organization_contracts__organization_id %}
Unique identifier for the organization. Coalesced from organization_contracts or subscriptions to ensure consistent organization context for both contract-linked and standalone subscriptions.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__deel_organization_id %}
Deel organization ID mapped from Hofy organization ID for cross-system integration.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__subscription_id %}
Unique identifier for the subscription. Links to subscription billing and pricing details.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__organization_contract_id %}
Unique identifier for the organization contract. Links to contract terms and seat allocations.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__subscription_option_id %}
Unique identifier for the subscription option. Links to specific subscription configuration choices.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__billing_entity_id %}
Unique identifier for the billing entity associated with the subscription option.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__organization_name %}
Name of the organization that owns the contract and subscription.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__organization_status %}
Current operational status of the organization. Values: 'active', 'inactive', 'suspended', 'archived', 'trial', 'archived_trial'.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__organization_size %}
Size classification of the organization (e.g., 'small', 'medium', 'large').
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__billing_frequency %}
Frequency of billing for the subscription (e.g., 'monthly', 'annual').
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__billing_type %}
Type of billing model for the subscription (e.g., 'per_seat', 'flat_rate').
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__subscription_price_currency %}
Currency code for the subscription price amount (e.g., 'USD', 'EUR').
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__subscription_unit_price_currency %}
Currency code for the subscription unit price amount.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__subscription_billed_amount %}
Total amount billed for the subscription.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__subscription_price_amount %}
Total price amount for the subscription.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__subscription_quantity %}
Quantity of subscription units (e.g., number of seats).
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__subscription_unit_price_amount %}
Price per unit for the subscription.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__subscription_start_date %}
Date when the subscription becomes active.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__subscription_end_date %}
Date when the subscription ends or expires.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__subscription_version %}
Version number of the subscription configuration.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__addon_id %}
Unique identifier for the addon associated with the organization contract.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__organization_contract_status %}
Current status of the organization contract (e.g., 'active', 'ended', 'cancelled').
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__organization_contract_type %}
Type of organization contract (e.g., 'standard', 'premium', 'enterprise').
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__organization_contract_start_on %}
Date when the organization contract becomes active.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__organization_contract_end_on %}
Date when the organization contract ends or expires.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__organization_contract_term %}
Duration term of the organization contract (e.g., '12_months', '24_months').
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__paid_seats %}
Number of paid seats allocated in the organization contract.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__monthly_seat_price_currency %}
Currency code for the monthly seat price amount.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__monthly_seat_price_amount %}
Monthly price amount per seat in the organization contract.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__do_not_renew %}
Boolean flag indicating whether the subscription should not be renewed automatically.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__billing_entity_name %}
Name of the billing entity associated with the subscription option.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__billing_entity_status %}
Current status of the billing entity (e.g., 'active', 'inactive').
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__billing_entity_created_at %}
Timestamp when the billing entity record was created.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__billing_entity_updated_at %}
Timestamp when the billing entity record was last updated.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__subscription_created_at %}
Timestamp when the subscription record was created.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__subscription_updated_at %}
Timestamp when the subscription record was last updated.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__subscription_option_created_at %}
Timestamp when the subscription option record was created.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__subscription_option_updated_at %}
Timestamp when the subscription option record was last updated.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__organization_contract_created_at %}
Timestamp when the organization contract record was created.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__organization_contract_updated_at %}
Timestamp when the organization contract record was last updated.
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__is_it_service_desk_with_contract %}
Boolean flag indicating if this is an IT Service Desk subscription that has an associated organization contract (meaning it shares the same contract as an IT Seat subscription).
{% enddocs %}

{% docs int_deel_it_subscriptions_organization_contracts__subscription_without_organization_contract_billing_types %}
Array of billing types for subscriptions that don't have organization contracts (standalone subscriptions). Used to identify which subscription types are available without contracts.
{% enddocs %}
