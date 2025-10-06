
# stg_deel_payments__provider_settings

{% docs stg_deel_payments__provider_settings__provider_settings_id %}
Primary key
{% enddocs %}

{% docs stg_deel_payments__provider_settings__provider_settings_uuid %}
system public id
{% enddocs %}

{% docs stg_deel_payments__provider_settings__country %}
country where setting applies. If null, setting applies to all countries
{% enddocs %}

{% docs stg_deel_payments__provider_settings__currency %}
currency for which setting applies (either monetary or crypto). If null, setting applies to all currencies
{% enddocs %}

{% docs stg_deel_payments__provider_settings__provider %}
payment provider
{% enddocs %}

{% docs stg_deel_payments__provider_settings__type %}
type of setting, such as SLA, Cut Off, etc.
{% enddocs %}

{% docs stg_deel_payments__provider_settings__value %}
value of setting, such as P2D for SLA, 12:00 for Cut Off, etc.
{% enddocs %}

{% docs stg_deel_payments__provider_settings__label %}
custom label of setting, e.g., ‘Within 24 hours’ for SLA
{% enddocs %}

{% docs stg_deel_payments__provider_settings__created_at %}
Timestamp when the provider setting record was created
{% enddocs %}

{% docs stg_deel_payments__provider_settings__updated_at %}
Timestamp when the provider setting record was last updated
{% enddocs %}
