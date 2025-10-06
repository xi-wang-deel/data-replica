# stg_deel_payments__method_validations

{% docs stg_deel_payments__method_validations__payment_method_validation_id %}
Primary key
{% enddocs %}

{% docs stg_deel_payments__method_validations__payment_method_uuid %}
References `payments.method.uuid`
{% enddocs %}

{% docs stg_deel_payments__method_validations__type %}
validation type performed on method: verification, provider, manual
{% enddocs %}

{% docs stg_deel_payments__method_validations__status %}
validation status: failed, successful
{% enddocs %}

{% docs stg_deel_payments__method_validations__verification_category %}
Category for verification type of method validation
{% enddocs %}

{% docs stg_deel_payments__method_validations__verification_status %}
Status for verification type of method validation
{% enddocs %}

{% docs stg_deel_payments__method_validations__verification_score %}
The score relating to how well the beneficiary name and the contractor name match. 0 is not at all and 100 is perfect match.
{% enddocs %}

{% docs stg_deel_payments__method_validations__validated_at %}
timestamp when validation was performed, provided by server
{% enddocs %}

{% docs stg_deel_payments__method_validations__data %}
JSON object containing validation details, e.g., error messages, invalid fields, etc.
{% enddocs %}