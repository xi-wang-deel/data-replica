# stg_deel_cards__users

{% docs stg_deel_cards__users__card_user_id %}
Primary key
{% enddocs %}

{% docs stg_deel_cards__users__contractor_id %}
References to deel.profile.id
{% enddocs %}

{% docs stg_deel_cards__users__service_id %}
Id of the service id. Used to differentiate between application environments. Originally the production database was used across environments like demo and dev, however this is no longer the case and production database needs to clean up dev/demo data as it’s no longer used, references to cards.services.id.
{% enddocs %}

{% docs stg_deel_cards__users__billing_address_id %}
Id of the billing address of the user, references to cards.addresses.id
{% enddocs %}

{% docs stg_deel_cards__users__delivery_address_id %}
Id of the delivery address of the user, references to cards.addresses.id
{% enddocs %}

{% docs stg_deel_cards__users__customer_hash_id %}
Related to external card service providers. This is the customer hash id for NIUM.
{% enddocs %}

{% docs stg_deel_cards__users__first_name %}
First name of the user
{% enddocs %}

{% docs stg_deel_cards__users__last_name %}
Last name of the user
{% enddocs %}

{% docs stg_deel_cards__users__nationality %}
2-letter ISO Alpha-2 country code denoting the customer’s citizenship
{% enddocs %}

{% docs stg_deel_cards__users__email %}
Email of the user as the external provider (e.g NIUM) stores it in their system and ours mirrors their data
{% enddocs %}

{% docs stg_deel_cards__users__mobile %}
For NIUM this mobile does not have the country code as they separate this in their db and ours mirrors their data
{% enddocs %}

{% docs stg_deel_cards__users__country_code %}
2-letter ISO Alpha-2 country code denoting the country prefix code to the customer’s mobile number
{% enddocs %}

{% docs stg_deel_cards__users__compliance_status %}
Related to external card service providers. This is the NIUM compliance status.
{% enddocs %}

{% docs stg_deel_cards__users__is_active %}
If the user is active
{% enddocs %}

{% docs stg_deel_cards__users__is_verified %}
If the user is verified
{% enddocs %}

{% docs stg_deel_cards__users___fivetran_deleted %}
Whether or not the record is deleted according to Fivetran
{% enddocs %}

{% docs stg_deel_cards__users__date_of_birth %}
Date of birth of the user, for NIUM the minimum customer age should be 18 years (need to discuss with your NIUM account manager for any special use-cases)
{% enddocs %}

{% docs stg_deel_cards__users__created_at %}
When the record was created
{% enddocs %}

{% docs stg_deel_cards__users__updated_at %}
When the record was last updated
{% enddocs %}

{% docs stg_deel_cards__users__deleted_at %}
When the record was deleted
{% enddocs %}

{% docs stg_deel_cards__users___fivetran_synced %}
When the record was synced in Fivetran
{% enddocs %}

{% docs stg_deel_cards__users___tnc_accepted_at %}
Time the user accepted Terms and Conditions
{% enddocs %}
