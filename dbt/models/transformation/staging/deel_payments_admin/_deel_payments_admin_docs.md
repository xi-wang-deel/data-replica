# stg_deel_payments_admin__payment_request_parts

{% docs stg_deel_payments_admin__payment_request_parts__payment_request_part_id %}
Standard auto incrementing identifier
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__payment_request_id %}
ID of the related record in the `payments_admin.PaymentRequest` table
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__request_id %}
ID (cuid) of the related record in the `PaymentRequest.requestId + method_version_id`
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__external_id %}
Our internal PSP identifier, assigned when the `payment_request_part` is successfully initiated, equals to `bts.PaymentRequests.uuid`
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__method_chain_id %}
Related payment method in `payments.Method.method_chain_id` table
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__method_uuid %}
Related payment method version in `payments.Method.method_uuid` table
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__manual_psp %}
Payment provider identifier that was used to send the money for this payment request part manually in the psp portal
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__provider_ref %}
An external PSP identifier, used for manual reconciliation and investigation, optionally assigned when the `payment_request_part` is successfully initiated, equals to `bts.PaymentAttempts.provider_ref`
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__status %}
Status of the payment part
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__automation_status %}
Shows the status of the payment automation process: 
 * SKIPPED - payment part was not automated or is ineligible for the automation 
 * PENDING - payment part is pending automation 
 * IN_PROGRESS - the intermediary status that payment part is set to when it is started going through the automation process 
 * SUCCEEDED - the automation process was successful and payment was initiated automatically 
 * FAILED - the automation process failed and payment part requires manual action
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__automation_result_message %}
Returned message from request automation
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__automation_result_name %}
Returned result name from request automation
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__automation_result_reason %}
Returned result reason from request automation
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__amount %}
Amount to be paid by this particular `payment_request_part`, calculated as `PaymentRequest.amount * payment_request_part.funds_distribution / 100`
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__funds_distribution %}
Funds distribution in percentage, represents the part of related `PaymentRequest.amount` to be paid in scope of this specific `payment_request_part`
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__retried_with %}
ID of the `payment_request_part` that was retried
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__is_manually_paid %}
Flag to denote if the payment part was manually paid
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__created_at %}
Timestamp to denote when the payment part was created
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__updated_at %}
Timestamp to denote when the payment part was updated
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__initiated_at %}
Timestamp to denote when the payment part was initiated by API
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__execution_date %}
The date when the payment_request_part should be executed to reach the beneficiary's bank account on time
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__beneficiary_details %}
<b>SENSITIVE</b> JSON with all the requirements related to the beneficiary destination account that will be passed to the payment provider, the requirements can vary depending on the provider
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__automation_result %}
JSON with automation result
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__debtor_details %}
<b>SENSITIVE</b> JSON with the debtor account details (Usually a deel account) where the money will be deducted, the format is defined by the payment provider
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__payment_request_payload %}
<b>SENSITIVE</b> JSON containing the details of the data used to create the payment request
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__psp_request_payload %}
<b>SENSITIVE</b> JSON with the payment request details sent to the payment provider. The content depends on the provider
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__psp_response_payload %}
<b>SENSITIVE</b> JSON with the payment provider response after the payment request was initiated
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__is_debit_confirmed %}
Indicates if the money has reached the beneficiary's account
{% enddocs %}

{% docs stg_deel_payments_admin__payment_request_parts__debit_confirmation_data %}
<b>SENSITIVE</b> JSON with the metadata related the debit confirmation, it can contain treasuryId and information from banks
{% enddocs %}

# stg_deel_payments_admin__payment_requests

{% docs stg_deel_payments_admin__payment_requests__request_id %}
Primary key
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


# stg_deel_payments_admin__payout_packages

{% docs stg_deel_payments_admin_payout_packages__payout_package_id %}
Primary key
{% enddocs %}

{% docs stg_deel_payments_admin_payout_packages__reference %}
ID (cuid) of the related record in the employment.PayoutPackage table
{% enddocs %}

{% docs stg_deel_payments_admin_payout_packages__package_name %}
Name of the payout package
{% enddocs %}

{% docs stg_deel_payments_admin_payout_packages__is_ocp %}
Custom boolean field. True if name has "OCP" substring.
{% enddocs %}

{% docs stg_deel_payments_admin_payout_packages__created_at %}
When payout package is created
{% enddocs %}

{% docs stg_deel_payments_admin_payout_packages__updated_at %}
When payout package is updated lastly
{% enddocs %}


# stg_deel_payments_admin__assignment_rules

{% docs stg_deel_payments_admin__assignment_rules__assignment_rule_id %}
Primary key
{% enddocs %}

{% docs stg_deel_payments_admin__assignment_rules__assignee_user_id %}
id of the user to whom the payment request part is assigned on rule match, reference to public.Users.id
{% enddocs %}

{% docs stg_deel_payments_admin__assignment_rules__country %}
auto-assign payment request part if this matches PaymentRequests.employment_country
{% enddocs %}

{% docs stg_deel_payments_admin__assignment_rules__created_at %}
Timestamp when the assignment rule record was created
{% enddocs %}
