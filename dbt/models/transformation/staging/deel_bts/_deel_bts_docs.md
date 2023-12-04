# stg_deel_bts__payment_requests

{% docs stg_deel_bts__payment_requests__bts_request_id %}
Primary key
{% enddocs %}

{% docs stg_deel_bts__payment_requests__uuid %}
A unique id to be used with the PSP. This is usually the ID that will be needed to looked up in external portals. Should be a 16 character, alphanumeric nanoid, but some old records use the external_reference directly. The 16 character choice mostly comes from limits of downstream systems where they have strict limits.
{% enddocs %}

{% docs stg_deel_bts__payment_requests__bts_currency %}
The currency that the transaction is to be completed in. Uses ISO-4217 format.
{% enddocs %}

{% docs stg_deel_bts__payment_requests__bts_status %}
The status of the request: 
PENDING - The request has been received but has not yet been sent to the downstream PSP. 
IN_PROGRESS - The request has been sent to a downstream PSP and is still being processed. 
PENDING_RETRY - The request has previously been attempted, but is ready to be tried again (e.g. using a different provider. 
FAILED - The request was attempted and failed. This is a terminal state. 
SUCCESS - The request has been attempted and was successful. This may be a terminal state. It is important to note that requests can move from success to failed. An example where this may occur is if a creditors bank receives the money the request will be marked as successful. However, if the bank then returns the money for whatever reason the request will move to failed.
{% enddocs %}

{% docs stg_deel_bts__payment_requests__bts_purpose %}
`SENSITIVE` The reason for the payment. For example, SALARY denotes a payment that was paying an employees salary.
{% enddocs %}

{% docs stg_deel_bts__payment_requests__bts_amount %}
The amount of money to be transferred in the currency specified by the currency column.
{% enddocs %}

{% docs stg_deel_bts__payment_requests__bts_request_created_at %}
Timestamp when the bts request record was created
{% enddocs %}

{% docs stg_deel_bts__payment_requests__bts_request_updated_at %}
Timestamp when the bts request record was last updated
{% enddocs %}

{% docs stg_deel_bts__payment_requests__data %}
`SENSITIVE` JSON object containing all of the creditors details. The format for this varies based on specific requirements for a country. A detailed breakdown of the requirements for each country is provided in the bts docs: https://bts-docs.deel.network/
{% enddocs %}
