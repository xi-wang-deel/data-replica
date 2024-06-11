

# stg_deel_cards__request_for_informations


{% docs stg_deel_cards__request_for_informations__card_rfi_id %}
Primary key
{% enddocs %}

{% docs stg_deel_cards__request_for_informations__card_user_id %}
ID of the user which the information is asked, references to “cards”.“Users”.“id”
{% enddocs %}

{% docs stg_deel_cards__request_for_informations__external_id %}
The id of the RFI in the external provider (a.k.a rfiHashId for NIUM)
{% enddocs %}

{% docs stg_deel_cards__request_for_informations__external_service %}
External service asking for the information
{% enddocs %}

{% docs stg_deel_cards__request_for_informations__type %}
Type of information (document, data…)
{% enddocs %}

{% docs stg_deel_cards__request_for_informations__description %}
Short description of the field which the information is needed
{% enddocs %}

{% docs stg_deel_cards__request_for_informations__remarks %}
Explains why the request for information was created (e.g: Expired passport, document image not legible)
{% enddocs %}

{% docs stg_deel_cards__request_for_informations__is_mandatory %}
If the information is mandatory
{% enddocs %}

{% docs stg_deel_cards__request_for_informations__is_provided %}
If the information has been provided
{% enddocs %}

{% docs stg_deel_cards__request_for_informations___fivetran_deleted %}
Whether or not the record has been deleted according to Fivetran
{% enddocs %}

{% docs stg_deel_cards__request_for_informations__created_at %}
When the record was created
{% enddocs %}

{% docs stg_deel_cards__request_for_informations__updated_at %}
When the record was last updated
{% enddocs %}

{% docs stg_deel_cards__request_for_informations__deleted_at %}
When the record was deleted
{% enddocs %}

{% docs stg_deel_cards__request_for_informations___fivetran_synced %}
When the record was synced via Fivetran
{% enddocs %}
