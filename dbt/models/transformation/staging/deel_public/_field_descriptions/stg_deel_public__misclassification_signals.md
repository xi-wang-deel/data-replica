# stg_deel_public__misclassification_signals

{% docs stg_deel_public__misclassification_signals__signal_id %}
PK of the table
{% enddocs %}

{% docs stg_deel_public__misclassification_signals__contract_id %}
Contract ID that the signal is related to 
{% enddocs %}

{% docs stg_deel_public__misclassification_signals__data_point %}
Data point that the signal is related to
{% enddocs %}

{% docs stg_deel_public__misclassification_signals__status %}
Status of the signal
{% enddocs %}

{% docs stg_deel_public__misclassification_signals__created_at %}
Timestamp of when the misclassifcation signal was created
{% enddocs %}

{% docs stg_deel_public__misclassification_signals__updated_at %}
Timestamp of when the misclassifcation signal was updated
{% enddocs %}

## stg_deel_public__platform_fees

{% docs stg_deel_public__platform_fees__platform_fee_id %}
ID of the platform fee 
{% enddocs %}

{% docs stg_deel_public__platform_fees__reference_id %}
Reference ID of the platform fee
{% enddocs %}

{% docs stg_deel_public__platform_fees__contract_id %}
Contract ID linked to the transaction
{% enddocs %}

{% docs stg_deel_public__platform_fees__service_report_id %}
Service report ID that connects service reports table with platform fee
{% enddocs %}

{% docs stg_deel_public__platform_fees__period_id %}
Period ID using the format of YYYY-MM. Works like a "issue month" of the transaction
{% enddocs %}

{% docs stg_deel_public__platform_fees__description %}
Description of the platform fee
{% enddocs %}

{% docs stg_deel_public__platform_fees__fee_type %}
Fee type that describes the source of the charge
{% enddocs %}

{% docs stg_deel_public__platform_fees__reference_type %}
Reference type of the platform fee
{% enddocs %}

{% docs stg_deel_public__platform_fees__service_report_type %}
Field that will describe in what service report type this platform fee is merged. 
{% enddocs %}

{% docs stg_deel_public__platform_fees__currency %}
Original currency
{% enddocs %}

{% docs stg_deel_public__platform_fees__target_currency %}
Currency being charged on the service report
{% enddocs %}

{% docs stg_deel_public__platform_fees__amount %}
Amount of the charge
{% enddocs %}

{% docs stg_deel_public__platform_fees__consolidate_into_platform_fee %}
Boolean used to know if this platform fee is merged with other in the service report type
{% enddocs %}

{% docs stg_deel_public__platform_fees__created_at %}
Creation of this charge on platform fee
{% enddocs %}

{% docs stg_deel_public__platform_fees__updated_at %}
Last update of this charge on platform fee
{% enddocs %}
