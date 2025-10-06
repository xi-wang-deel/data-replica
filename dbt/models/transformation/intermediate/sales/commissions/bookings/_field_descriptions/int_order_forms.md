# int_order_forms

{% docs int_order_forms__opportunity_id %}
Salesforce order form opportunity id
{% enddocs %}

{% docs int_order_forms__original_opportunity_id %}
The opportunity id of the superseded order form
{% enddocs %}

{% docs int_order_forms__is_superseded %}
Boolean flag for whether the order form is superseded or not
{% enddocs %}

{% docs int_order_forms__prepaid_contract_ids %}
A string list of all contract ids and status on an order form
{% enddocs %}

{% docs int_order_forms__prepaid_billing_client_contract_ids_array %}
An array of all distinct contract ids on an order form
{% enddocs %}

{% docs int_order_forms__first_contract_created_date %}
First created date for a contract on the opportunity
{% enddocs %}

{% docs int_order_forms__first_payment_date %}
First payment date for a contract on the opportunity
{% enddocs %}

{% docs int_order_forms__first_contract_created_date_local %}
First created date at the org local time zone for a contract on the opportunity
{% enddocs %}

{% docs int_order_forms__first_payment_date_local %}
First payment date at the org local time zone for a contract on the opportunity
{% enddocs %}

{% docs int_order_forms__has_valid_contract %}
Boolean to say if there is an active contract on the opportunity
{% enddocs %}

{% docs int_order_forms__organization_ids_array %}
An array of all organization ids associated with the contract
{% enddocs %}

{% docs int_order_forms__organization_ids %}
List of all organization ids associated with the contract
{% enddocs %}

{% docs int_order_forms__organization_id %}
Singular organization_id picked based on the contract with the greatest total_order_cost, prioritizing contracts that are not cancelled or terminated
{% enddocs %}

{% docs int_order_forms__is_paid %}
Boolean to say if there is a first payment date
{% enddocs %}

{% docs int_order_forms__is_active_order_form %}
current_date is between the order form start and end date
{% enddocs %}

{% docs int_order_forms__is_active_or_signed_order_form %}
Order form is active, or is between the signature date and start date
{% enddocs %}

{% docs int_order_forms__is_valid_order_form_today %}
Order form is unsynced (meaning no contract in admin), or is synced with at least 1 valid contract.
This removes any order form that was superseded (which would only has terminated), or order forms with only cancelled contracts.
{% enddocs %}