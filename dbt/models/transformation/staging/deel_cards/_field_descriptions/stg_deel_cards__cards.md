# stg_deel_cards__cards 

{% docs stg_deel_cards__cards__card_id %}
Primary key
{% enddocs %}

{% docs stg_deel_cards__cards__card_user_id %}
Id of the user that owns the card, references to “cards”.“Users”.“id”
{% enddocs %}

{% docs stg_deel_cards__cards__external_card_id %}
Id of the card in the external provider, physical cards for NIUM are created without an external id since deel ships generic cards that are not attached to any user (they do not have any names on it) once an user receives it the card is attached to the user with the activation code received in the box, at this point the external id is set
{% enddocs %}

{% docs stg_deel_cards__cards__logo_id %}
Specific column for the NIUM provider, usually all issued cards are tied to a “bucket”, deel might have multiple buckets but currently it is only allowed to use one (logoId=100) previously all cards were tied to the bucket 101 which were migrated to new cards and the old ones were terminated, some legacy rows did not track the logo id of the card, which is why the column might be null
{% enddocs %}

{% docs stg_deel_cards__cards__delivery_address_id %}
Address referencing where a physical card will/was delivered, references to “cards”.“Addresses”.“id”
{% enddocs %}

{% docs stg_deel_cards__cards__issuer %}
External provider that issued the card
{% enddocs %}

{% docs stg_deel_cards__cards__name %}
Name of the card
{% enddocs %}

{% docs stg_deel_cards__cards__pin %}
Numeric string used for security before using the card (e.g for paying), can have different requirements of the length (4 or 6) depending on the country, but we allow only 6
{% enddocs %}

{% docs stg_deel_cards__cards__type %}
Type of the card (physical or virtual)
{% enddocs %}

{% docs stg_deel_cards__cards__last_4 %}
Last 4 digits of the card. Null when last4 = '----' or last4 = '****'
{% enddocs %}

{% docs stg_deel_cards__cards__is_active %}
If the card is active, all physical card status is always INACTIVE during card creation, and you need to allow your cardholder to activate their card
{% enddocs %}

{% docs stg_deel_cards__cards__is_blocked %}
If the card is blocked
{% enddocs %}

{% docs stg_deel_cards__cards___fivetran_deleted %}
Whether or not the record is deleted according to Fivetran
{% enddocs %}

{% docs stg_deel_cards__cards__expiration_date %}
When the card expires
{% enddocs %}

{% docs stg_deel_cards__cards__termination_date %}
When the card has been terminated
{% enddocs %}

{% docs stg_deel_cards__cards__created_at %}
When the record was created
{% enddocs %}

{% docs stg_deel_cards__cards__updated_at %}
When the record was last updated
{% enddocs %}

{% docs stg_deel_cards__cards__deleted_at %}
When the record was deleted
{% enddocs %}

{% docs stg_deel_cards__cards___fivetran_synced %}
When the record was synced in Fivetran
{% enddocs %}

{% docs stg_deel_cards__cards__card_issuer %}
Identifies if issuer is NIUM (1) or Airwallex (2)
{% enddocs %}
