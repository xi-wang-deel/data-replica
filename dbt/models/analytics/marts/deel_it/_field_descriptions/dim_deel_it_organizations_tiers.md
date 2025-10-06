# dim_deel_it_organizations_tiers

{% docs dim_deel_it_organizations_tiers__unique_key %}
Surrogate key generated from organization_id, contract_id, and daily_date to ensure unique identification of each record. Each record represents a unique contract-day-organization combination for data integrity.
{% enddocs %}

{% docs dim_deel_it_organizations_tiers__organization_id %}
Unique identifier for the Deel IT organization.
{% enddocs %}

{% docs dim_deel_it_organizations_tiers__organization_created_date %}
Date when the organization was first created in the Deel IT platform.
{% enddocs %}

{% docs dim_deel_it_organizations_tiers__contract_created_date %}
Date when the associated contract was created in the system.
{% enddocs %}

{% docs dim_deel_it_organizations_tiers__contract_start_date %}
Date when the contract period officially begins and the organization transitions to Paid tier.
{% enddocs %}

{% docs dim_deel_it_organizations_tiers__contract_end_date %}
Date when the contract period ends. 
{% enddocs %}

{% docs dim_deel_it_organizations_tiers__contract_term %}
For organizations on paid tier, the length of their per_seat contract term. 
{% enddocs %}

{% docs dim_deel_it_organizations_tiers__organization_status %}
Current status of the organization (e.g., 'active', 'inactive'). Indicates if the organization is operational.
{% enddocs %}

{% docs dim_deel_it_organizations_tiers__contract_id %}
Unique identifier for the contract associated with this tier period. NULL for Free tier periods.
{% enddocs %}

{% docs dim_deel_it_organizations_tiers__monthly_seat_price_amount %}
Monthly cost per seat for the contract. NULL for Free tier periods.
{% enddocs %}

{% docs dim_deel_it_organizations_tiers__paid_seats %}
Number of paid seats included in the contract. NULL for Free tier periods.
{% enddocs %}

{% docs dim_deel_it_organizations_tiers__organization_tier %}
The tier status of the organization during this period: 'Free' or 'Paid'.
{% enddocs %}

{% docs dim_deel_it_organizations_tiers__valid_from %}
SCD2 field indicating when this tier period began. Same as daily_date for tier change events.
{% enddocs %}

{% docs dim_deel_it_organizations_tiers__valid_to %}
SCD2 field indicating when this tier period ended. NULL indicates the record is currently active.
{% enddocs %} 