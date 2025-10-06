# stg_deel_payments__payment_packages

{% docs stg_deel_payments__payment_packages__icp_id %}
ICP Id for 3rd party packages
{% enddocs %}

{% docs stg_deel_payments__payment_packages__payment_package_id %}
sequential internal id
{% enddocs %}

{% docs stg_deel_payments__payment_packages__legal_entity_id %}
id of legal entity for which payment package is created
{% enddocs %}

{% docs stg_deel_payments__payment_packages__s3_file_id %}
S3 copied file id from original file S3 key
{% enddocs %}

{% docs stg_deel_payments__payment_packages__automated_flow %}
Information about automated flow when package created first time, used in include payment requests into package flow
{% enddocs %}

{% docs stg_deel_payments__payment_packages__client_ref %}
external id of payment package, serves as idempotency key
{% enddocs %}

{% docs stg_deel_payments__payment_packages__creation_reasons %}
List of package creation reasons
{% enddocs %}

{% docs stg_deel_payments__payment_packages__creation_reasons_description %}
Package creation reason description
{% enddocs %}

{% docs stg_deel_payments__payment_packages__informational_status %}
Calculated basing on payment requests payer type updates
{% enddocs %}

{% docs stg_deel_payments__payment_packages__legal_entity_name %}
name of legal entity for which payment package is created
{% enddocs %}

{% docs stg_deel_payments__payment_packages__name %}
name of payment package
{% enddocs %}

{% docs stg_deel_payments__payment_packages__original_file_s3_key %}
Original file path uploaded by user
{% enddocs %}

{% docs stg_deel_payments__payment_packages__payment_type %}
type of corporate liability payment
{% enddocs %}

{% docs stg_deel_payments__payment_packages__payment_type_description %}
description provided when payment_type = OTHER
{% enddocs %}

{% docs stg_deel_payments__payment_packages__payroll_cycle_end %}
end date of payroll cycle for which payment package is created
{% enddocs %}

{% docs stg_deel_payments__payment_packages__payroll_cycle_start %}
start date of payroll cycle for which payment package is created
{% enddocs %}

{% docs stg_deel_payments__payment_packages__status %}
Calculated basing on payment requests status updates
{% enddocs %}

{% docs stg_deel_payments__payment_packages__created_at %}
record created at timestamp
{% enddocs %}

{% docs stg_deel_payments__payment_packages__updated_at %}
record updated at timestamp
{% enddocs %}

{% docs stg_deel_payments__payment_packages___fivetran_synced %}
fivetran sync timestamp
{% enddocs %}
