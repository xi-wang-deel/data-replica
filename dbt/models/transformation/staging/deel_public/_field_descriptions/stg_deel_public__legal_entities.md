# stg_deel_public__legal_entities

{% docs stg_deel_public__legal_entities__creator_profile_id %}
creator profile id
{% enddocs %}

{% docs stg_deel_public__legal_entities__individual_profile_id %}
individual profile id
{% enddocs %}

{% docs stg_deel_public__legal_entities__legal_entity_id %}
legal entity id
{% enddocs %}

{% docs stg_deel_public__legal_entities__legal_entity_uuid %}
legal entity uuid
{% enddocs %}

{% docs stg_deel_public__legal_entities__organization_id %}
organization id
{% enddocs %}

{% docs stg_deel_public__legal_entities__public_id %}
public generated id
{% enddocs %}

{% docs stg_deel_public__legal_entities__vat_id %}
vat id
{% enddocs %}

{% docs stg_deel_public__legal_entities__payroll_implementation_tracker_board_id %}
Implementation board id from monday.com
{% enddocs %}

{% docs stg_deel_public__legal_entities__address %}
legal entity address
{% enddocs %}

{% docs stg_deel_public__legal_entities__city %}
city
{% enddocs %}

{% docs stg_deel_public__legal_entities__country_code %}
country code
{% enddocs %}

{% docs stg_deel_public__legal_entities__debughash %}
""
{% enddocs %}

{% docs stg_deel_public__legal_entities__email %}
email address
{% enddocs %}

{% docs stg_deel_public__legal_entities__entity_type %}
entity type
{% enddocs %}

{% docs stg_deel_public__legal_entities__is_deel_shield %}
is shielded
{% enddocs %}

{% docs stg_deel_public__legal_entities__is_peo %}
Used to identity if the entity is a PEO entity
{% enddocs %}

{% docs stg_deel_public__legal_entities__is_gp_expenses_enabled %}
boolean are gp expenses enabled
{% enddocs %}

{% docs stg_deel_public__legal_entities__is_use_addressas_postal_address %}
boolean uses entity address as postal address
{% enddocs %}

{% docs stg_deel_public__legal_entities__legal_entity_country %}
legal entity country
{% enddocs %}

{% docs stg_deel_public__legal_entities__legal_type %}
legal entity type
{% enddocs %}

{% docs stg_deel_public__legal_entities__name %}
name of legal entity
{% enddocs %}

{% docs stg_deel_public__legal_entities__payment_method %}
GP indication for the payment method, deel means the payment goes through deel account
{% enddocs %}

{% docs stg_deel_public__legal_entities__phone %}
phone number related to legal entity
{% enddocs %}

{% docs stg_deel_public__legal_entities__postal_address %}
legal entity postal address 
{% enddocs %}

{% docs stg_deel_public__legal_entities__postaladdress_city %}
legal entity postaladdress city
{% enddocs %}

{% docs stg_deel_public__legal_entities__postaladdress_country %}
legal entity postal address country
{% enddocs %}

{% docs stg_deel_public__legal_entities__postaladdress_province %}
legal entity postal address province
{% enddocs %}

{% docs stg_deel_public__legal_entities__postaladdress_street %}
legal entity postal address street
{% enddocs %}

{% docs stg_deel_public__legal_entities__postaladdress_zip %}
legal entity postal address zip
{% enddocs %}

{% docs stg_deel_public__legal_entities__province %}
legal entity province
{% enddocs %}

{% docs stg_deel_public__legal_entities__registration_address %}
legal entity registration address
{% enddocs %}

{% docs stg_deel_public__legal_entities__registration_number %}
legal entity registration number
{% enddocs %}

{% docs stg_deel_public__legal_entities__street %}
legal entity street name
{% enddocs %}

{% docs stg_deel_public__legal_entities__handover_file_link %}
Link to the audit file in the Deel app when we audit a GP implementation
{% enddocs %}

{% docs stg_deel_public__legal_entities__handover_status %}
The status of when we execute audit for GP implementation. For entities with no data, the default value is “NOT STARTED”, as shown in admin
{% enddocs %}

{% docs stg_deel_public__legal_entities__handover_outcome %}
The outcome of when we execute audit for GP implementation. E.g, Successful or Unsuccessful
{% enddocs %}

{% docs stg_deel_public__legal_entities__was_onboarded_with_existing_payroll_provider %}
boolean legal entity was_onboarded_with_existing_payroll_provider
{% enddocs %}

{% docs stg_deel_public__legal_entities__zip %}
legal entity zip code
{% enddocs %}

{% docs stg_deel_public__legal_entities__created_at %}
legal entity created at
{% enddocs %}

{% docs stg_deel_public__legal_entities__deleted_at %}
legal entity soft deleted at 
{% enddocs %}

{% docs stg_deel_public__legal_entities__onboarding_completed_at %}
legal entity completed onboarding at 
{% enddocs %}

{% docs stg_deel_public__legal_entities__updated_at %}
legal entity detailed updated at
{% enddocs %}

{% docs stg_deel_public__legal_entities___fivetran_deleted %}
legal entity fivetran deleted
{% enddocs %}

{% docs stg_deel_public__legal_entities___fivetran_synced %}
legal entity synced at
{% enddocs %}

{% docs stg_deel_public__legal_entities__is_registration_action_required %}
TRUE if the registration status is in DRAFT
{% enddocs %}

{% docs stg_deel_public__legal_entities__archived_at %}
Date when it was archived. If active, should be null
{% enddocs %}

{% docs stg_deel_public__legal_entities__registration_status %}
Indicates the registration status of an entity
{% enddocs %}

{% docs stg_deel_public__legal_entities__industry_name %}
User-provided industry name if not in the default list.
{% enddocs %}

{% docs stg_deel_public__legal_entities__sic_number %}
Standard Industrial Classification code identifying the industry of the legal entity.
{% enddocs %}

{% docs stg_deel_public__legal_entities__division %}
High-level classification of industries by economic sector e.g. "Agriculture, Forestry, and Fishing".
{% enddocs %}

{% docs stg_deel_public__legal_entities__sic_code %}
4-digit code representing a specific industry or activity.
{% enddocs %}

{% docs stg_deel_public__legal_entities__industry %}
Description of the industry or economic activity.
{% enddocs %}

{% docs stg_deel_public__legal_entities__industry_category %}
Category of the industry selection. 'industry not listed' means the industry was not found in the predefined list.
{% enddocs %}

{% docs stg_deel_public__legal_entities__is_eor_local_payments_enabled %}
Indicates if extra management fee is applied for local payments in eor or shield contracts in this entity.
{% enddocs %}

{% docs stg_deel_public__legal_entities__has_embedded_managed_experience_enabled %}
Indicates if the legal entity is a managed embedded payroll entity (not self served).
{% enddocs %}

{% docs stg_deel_public__legal_entities__is_fx_config_enabled %}
TRUE indicates the entity could have FX operations in their payroll. 
The FX dimensions should be queried at cycle level in payroll cycle models
{% enddocs %}

{% docs stg_deel_public__legal_entities__product_codes %}
List of product codes associated with the legal entity.
The product code's original values were renamed as the following:
- IMM = mob
- HCG or HCUS = ic
- DENG = eng
- DIT = it
- DHR = dhr
- DSP or OTHR = other
- other names = original name in lower case
{% enddocs %}

{% docs stg_deel_public__legal_entities__is_use_address_as_business_address %}
Use registered address as business address
{% enddocs %}