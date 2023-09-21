# stg_deel_payments__method

{% docs deel_payments_method__id %}
Standard auto incrementing identifier. It's currently referenced in `public.withdraw_method.payload->>deel` column and `public.client_method.payload->>deel`
{% enddocs %}

{% docs deel_payments_method__uuid %}
UUID of the method.
{% enddocs %}

{% docs deel_payments_method__method_chain_id %}
Id of the method versions chain. When the method data is edited - new method is created with the same method_chain_id.
{% enddocs %}

{% docs deel_payments_method__status %}
Some providers will need to approve a new method before it can be used. For other providers the method will be created with the APPROVED status.
- NEW: The method has been newly created.
- PENDING: The payment provider has been called and the new method is waiting for callback approval.
- FAILED: The method creation was attempted and failed. This is a terminal state.
- APPROVED: The method creation has been attempted and was successful.
{% enddocs %}

{% docs deel_payments_method__provider %}
Represents the external PSP in which the method belongs. Details in the data column are formatted are stored against the specific payment provider specified.
{% enddocs %}

{% docs deel_payments_method__client_ref %}
The client-side id of the entity the method belongs to. References different external resources depending on client_type:
- CONTRACTOR_V1 - public.profile.id
- CLIENT_V1 - public.profile.id
- EOR_V1 - public.profile.id
- GP_V1 - employment.employees.id
- GP_V2 - public.contract.oid
- HRIS_V1 - public.hris_profiles.id
- PEO_V1 - public.profile.id
- THIRD_PARTY_V1 - used by Payroll team for tax authorities bank details
- TREASURY_V1 - used by Treasury team for fund transfers between Deel accounts
{% enddocs %}

{% docs deel_payments_method__provider_ref %}
For contractors, the provider ref is unique for the profile id, so there can't be multiple methods. 
For client methods, there can be multiple methods belonging to the same user with the same provider ref.
{% enddocs %}

{% docs deel_payments_method__default %}
Represents if the method is selected as preferred.
{% enddocs %}

{% docs deel_payments_method__is_active_version %}
Represents if the method record contains the active version of method data among all method versions with same method_chain_id.
{% enddocs %}

{% docs deel_payments_method__data %}
JSON object with method details. i.e: address, account information. Every method has a "currency" field which is the target currency of the transfer, except for coinbase which has `withdrawalCurrency`. 
The blob is specifically formatted against the provider of the data row, and are not reusable with any other provider options.
{% enddocs %}

{% docs deel_payments_method__created_at %}
{% enddocs %}

{% docs deel_payments_method__updated_at %}
{% enddocs %}

{% docs deel_payments_method__archived_at %}
{% enddocs %}

{% docs deel_payments_method__method_name %}
Name for the method given by the user.
{% enddocs %}

{% docs deel_payments_method__client_type %}
The client type. A (client_type, client_ref) pair represents a unique method owner.
{% enddocs %}

{% docs deel_payments_method__funds_distribution %}
Percentage of funds distribution between methods (bank accounts) of client/employee.
{% enddocs %}

{% docs deel_payments_method__country_code %}
Country code of lead. It is registered as alpha2 country code.
{% enddocs %}