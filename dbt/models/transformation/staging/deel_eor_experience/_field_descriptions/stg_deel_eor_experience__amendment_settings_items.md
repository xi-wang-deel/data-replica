


-- AMENDMENT SETTINGS ITEMS

{% docs deel_eor_experience__amendment_settings_items__amendment_settings_item_id %}
Primary key Id of the settings item
{% enddocs %}

{% docs deel_eor_experience__amendment_settings_items__amendment_settings_id %}
Foreign key to amendment settings for one-to-many relationships
{% enddocs %}

{% docs deel_eor_experience__amendment_settings_items__item %}
Amendment setting item (salary, variable compensations, etc.) that this setting will be applied to
{% enddocs %}

{% docs deel_eor_experience__amendment_settings_items__setting_type %}
Amendment setting item type

Values:
-LEGAL - triggering a legal flow for the amendment
-INSTANT - allowing instant amendments, or no automatic sendout for specific amendment items.

{% enddocs %}
