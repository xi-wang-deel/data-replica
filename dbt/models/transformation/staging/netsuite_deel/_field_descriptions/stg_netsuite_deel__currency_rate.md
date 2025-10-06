# stg_netsuite_deel__currency_rate

{% docs stg_netsuite_deel__currency_rate__currency_rate_id %}
Primary key for the table and unique identifier for a currency rate record
{% enddocs %}

{% docs stg_netsuite_deel__currency_rate__external_id %}
External reference identifier for the currency rate entry
{% enddocs %}

{% docs stg_netsuite_deel__currency_rate__transaction_currency_id %}
Identifier for the transaction currency in the currency rate
{% enddocs %}

{% docs stg_netsuite_deel__currency_rate__base_currency_id %}
Identifier for the base currency in the currency rate
{% enddocs %}

{% docs stg_netsuite_deel__currency_rate__fx_source_method %}
Method used to determine the foreign exchange rate (DIRECT or MANUAL)
{% enddocs %}

{% docs stg_netsuite_deel__currency_rate__exchange_rate %}
Conversion rate between the transaction and base currencies
{% enddocs %}

{% docs stg_netsuite_deel__currency_rate__effective_date %}
Date on which the currency rate becomes effective
{% enddocs %}

{% docs stg_netsuite_deel__currency_rate__last_modifed_by %}
Timestamp of the user who last modified the currency rate
{% enddocs %}

{% docs stg_netsuite_deel__currency_rate__last_modified_date %}
Timestamp of when the currency rate was last modified
{% enddocs %}

{% docs stg_netsuite_deel__currency_rate__date_deleted %}
Date on which the currency rate record was deleted, if applicable
{% enddocs %}

{% docs stg_netsuite_deel__currency_rate___fivetran_deleted %}
Indicates whether the record was soft deleted by Fivetran
{% enddocs %}

{% docs stg_netsuite_deel__currency_rate___fivetran_synced %}
Timestamp of the last sync performed by Fivetran
{% enddocs %}