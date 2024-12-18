# stg_deel_payments_admin__payment_requests

{% docs stg_deel_payments_admin__payment_requests__request_id %}
Primary key
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__payment_request_id %}
Unique payment request identifier, it’s the idempotency key that should be used for safely retrying payment requests preventing sending the money twice in case of a timeout or server error when is unknown if the payment started or not
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__external_id %}
<b>SENSITIVE</b> Reference id passed to the final payment provider (example: JPMORGAN), if the provider is bts it references bts.PaymentRequests.uuid, it also represents the final payment provider idempotency key
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__legal_entity_id %}
Legal entity id, references public.LegalEntities.id
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__payroll_id %}
payroll id related to the payment request, references public.Payrolls.id column
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__beneficiary_id %}
External beneficiary identifier, it’s up to the API user to set this field, however it often references public.Contract.oid column
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__beneficiary_profile_id %}
The profile id of the beneficiary, referring public.profile.id
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__payout_package_id %}
related payout package, references payments_admin.payout_packages.id
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__manual_psp %}
Payment provider identifier that was used to send the money for this payment request manually in the psp portal
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__purpose_code %}
Identifier denoting the purpose of the payment request
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__product %}
Deel product identifier related to the payment request:
EOR, GLOBAL_PAYROLL, THIRd_PARTY_V1, etc.
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__status %}
Status of the payment request
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__employment_country %}
Country associated to the beneficiary
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__initiated_via %}
Type of payment requests initiation, if manual it means an admin user initiated the payment, if API it means the payment was initiated programmatically
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__legal_entity_name %}
column to denote the legal entity name, references public.LegalEntities.name
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__beneficiary_name %}
<b>SENSITIVE</b> The name associated to the beneficiary
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__beneficiary_type %}
Classification of the beneficiary
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__beneficiary_bank_name %}
Bank name of the beneficiary
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__beneficiary_account_number %}
Account number of the beneficiary
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__payment_reference %}
<b>SENSITIVE</b> The payment reference that will be sent to the payment provider, if the final psp supports setting the reference, it will show up in the beneficiary bank statement
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__debtor_provider %}
Provider of the debtor
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__currency %}
Currency of the amount to send
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__payout_type %}
specifies either payout type is net salary or off-cycle or liabilities
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__payer %}
source of debtor details
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__amount %}
The amount of money to be transferred in the currency specified by the currency column. This amount is guaranteed to be received by the beneficiary
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__payroll_is_offcycle %}
column to denote if the payment request is related to an offcycle
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__payroll_cycle_start %}
column to denote payroll start cycle
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__payroll_cycle_end %}
column to denote payroll end cycle
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__max_arrival_time %}
Timestamp to specify max date when the money for this payment request is supposed to reach the beneficiary’s bank account. This is used mostly for filtering and running payroll however it’s NOT used for the actual payment process, so it is NOT guaranteed in any how that the money will actually arrive by this date
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__request_initiated_at %}
Timestamp to denote when the payment request was accepted by the payment provider
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__request_created_at %}
Timestamp when the record was created
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__request_updated_at %}
Timestamp when the record was last updated
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__request_deleted_at %}
Timestamp when the record was deleted
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__psp_request_payload %}
<b>SENSITIVE</b> JSON with the payment request details sent to the payment provider. The content depends on the provider
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__psp_response_payload %}
<b>SENSITIVE</b> JSON with the payment provider response after the payment request was initiated
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__payment_request_payload %}
<b>SENSITIVE</b> JSON containing the details of the data used to create the payment request
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__beneficiary_details %}
<b>SENSITIVE</b> JSON with all the requirements related to the beneficiary destination account that will be passed to the payment provider, the requirements can vary depending on the provider
{% enddocs %}

{% docs stg_deel_payments_admin__payment_requests__debtor_details %}
<b>SENSITIVE</b> JSON with the debtor account details (Usually a deel account) where the money will be deducted, the format is defined by the payment provider
{% enddocs %}
