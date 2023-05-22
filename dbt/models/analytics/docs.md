
{% docs contract_status %}

Contracts can be one of the following statuses:

| status                        | description                                |
|-------------------------------|--------------------------------------------|
| in_progress                   | Contract is in progress                    |
| waiting_for_employee_contract | Contract is waiting for employee contract  |
| awaiting_deposit_payment      | Contract is awaiting deposit payment       |
| completed                     | Contract is completed                      |
| waiting_for_client_payment    | Contract is waiting for client payment     |
| new                           | Contract is new                            |
| under_review                  | Contract is under review                   |
| processing_payment            | Contract is processing payment             |
| user_cancelled                | Contract has been cancelled by the user    |
| rejected                      | Contract has been rejected                 |
| waiting_for_eor_sign          | Contract is waiting for EOR signature      |
| waiting_for_contractor_sign   | Contract is waiting for contractor sign    |
| waiting_for_employee_sign     | Contract is waiting for employee signature |
| onboarding                    | Contract is onboarding                     |
| waiting_for_client_sign       | Contract is waiting for client signature   |

{% enddocs %}

{% docs contract_type_group %}

Contract type groups can be one of the following statuses:

| status    | description                        |
|-----------|------------------------------------|
| eor       | Contract is EOR contract           |
| milestone | Contract is milestone contract     |
| fixed     | Contract is fixed contract         |
| payg      | Contract is pay-as-you-go contract |
| other     | Contract is other type of contract |


{% enddocs %}

{% docs new_or_renewal_payment %}

Contract new_or_renewal_payment can be one of the following statuses:

| status     | description                                 |
|------------|---------------------------------------------|
| no_payment | Contract has not reached first payment date |
| new        | Contract has been paid once                 |
| renewal    | Contract has been paid more than once       |


{% enddocs %}

{% docs revenue_stream %}
Name of a given revenue stream - every single revenue stream has it's own name. Examples: advanceFee, deelShield, saasFees
{% enddocs %}

{% docs revenue_category %}
Revenue name groped into categories, for example, eor_revenue + eor_revenue_grid = EOR
{% enddocs %}

{% docs bod_revenue_category %}
High level revenue category, only for the BoD purposes
{% enddocs %}

{% docs revenue_type %}
Indicates if revenue is recognised on the individual or company level
{% enddocs %}

{% docs transaction_id %}
Technical ID representing transaction ID from fact_transactions table
{% enddocs %}

{% docs invoice_id %}
Technical ID representing invoice ID from fact_invoices table
{% enddocs %}

{% docs contract_id %}
Technical ID representing contract ID (numerical value) from fact_contracts table
{% enddocs %}

{% docs contract_oid %}
Technical OID representing contract OID (text value) from fact_contracts table
{% enddocs %}

{% docs invoice_created_at %}
The date when invoice was created
{% enddocs %}

{% docs invoice_issued_at %}
The date when invoice was issued
{% enddocs %}

{% docs invoice_paid_at %}
The date when client clicked paid in our app. It's not the moment we get money!
{% enddocs %}

{% docs client_name %}
The name of the client (first name + last name)
{% enddocs %}

{% docs client_email %}
Email of the client
{% enddocs %}

{% docs client_country %}
Email of the client
{% enddocs %}


{% docs job_title %}
Contractor / employee job title, for example: Trader / Software Engineer
{% enddocs %}

{% docs employee_legal_name %}
Employee name given on the contract (usually first + last name)
{% enddocs %}

{% docs employee_email %}
Employee email address
{% enddocs %}

{% docs employment_type %}

{% enddocs %}

{% docs employment_country %}

{% enddocs %}

{% docs invoice_currency %}

{% enddocs %}

{% docs contract_currency %}
Contract currency. Currency in which employee or contractor gets paid.
{% enddocs %}

{% docs fx_rate %}

{% enddocs %}

{% docs health_benefit_usd %}

{% enddocs %}

{% docs health_fee_usd %}

{% enddocs %}

{% docs pension_fee_usd %}

{% enddocs %}

{% docs total_eor_grid_revenue %}

{% enddocs %}

{% docs card_transaction_id %}
{% enddocs %}

{% docs card_id %}
{% enddocs %}

{% docs parent_invoice_id %}
{% enddocs %}

{% docs withdrawal_id %}
{% enddocs %}

{% docs advance_id %}
{% enddocs %}

{% docs profile_id %}
{% enddocs %}

{% docs revenue_stream_id %}
{% enddocs %}

{% docs revenue_date %}
{% enddocs %}

{% docs invoice_amount %}
{% enddocs %}

{% docs management_fee %}
{% enddocs %}

{% docs management_fee_usd %}
{% enddocs %}

{% docs eor_country %}
{% enddocs %}

{% docs eor_type %}
{% enddocs %}

{% docs eor_email %}
{% enddocs %}

{% docs eor_name %}
{% enddocs %}

{% docs eor_management_commission %}
{% enddocs %}

{% docs mobility_revenue %}
{% enddocs %}

{% docs mobility_revenue_usd %}
{% enddocs %}

{% docs adjustments %}
{% enddocs %}

{% docs adjustments_usd %}
{% enddocs %}

{% docs invoice_status %}
{% enddocs %}

{% docs revenue_amount %}
{% enddocs %}

{% docs revenue_amount_usd %}
{% enddocs %}

{% docs fee_type %}
{% enddocs %}

{% docs eor_contract_id %}
Unique ID of an EOR contract/quote.
{% enddocs %}

{% docs team_id %}
{% enddocs %}

{% docs organization_id %}
{% enddocs %}

{% docs client_profile_id %}
{% enddocs %}

{% docs contractor_profile_id %}
{% enddocs %}

{% docs pricing_amount %}
{% enddocs %}

{% docs service_fee %}
{% enddocs %}

{% docs team_fee_percent %}
{% enddocs %}

{% docs is_shielded %}
{% enddocs %}

{% docs reason_for_trial %}
{% enddocs %}

{% docs trial_end_at %}
{% enddocs %}

{% docs pricing_group %}
{% enddocs %}

{% docs pricing_type %}
{% enddocs %}

{% docs valid_from %}
{% enddocs %}

{% docs case_rev_surrogate_key_lp %}
{% enddocs %}

{% docs onboarding_id %}
Unique identifier of an employee onboarding record (from New Employee Manager).
{% enddocs %}

{% docs is_completed %}
Flag (T/F) - is onboarding on one of following statuses:
- Cancelled
- Active
- Onboarded
- PostOnboarding
{% enddocs %}

{% docs step0_has_client_signed_sow %}
Flag (T/F) - was onboarding initiated by signing SOW by a client?
{% enddocs %}

{% docs step0_client_signed_sow_timestamp %}
Timestamp when client signed SOW and employee onboarding record was created / initiated.
{% enddocs %}

{% docs step1_has_employee_clicked_activation_link %}
Flag (T/F) - has employee clicked activation link?
{% enddocs %}

{% docs step1_employee_clicked_activation_link_timestamp %}
Timestamp when employee clicked activation link sent via email.
{% enddocs %}

{% docs step1_hours_to_completed_since_onboarding_created %}
Time difference in hours between onboarding was initated and employee clicked activation link. Dimension required in cohort analysis.
{% enddocs %}

{% docs step1_days_to_completed_since_onboarding_created %}
Time difference in days between onboarding was initated and employee clicked activation link. Dimension required in cohort analysis.
{% enddocs %}

{% docs step1_weeks_to_completed_since_onboarding_created %}
Time difference in weeks between onboarding was initated and employee clicked activation link. Dimension required in cohort analysis.
{% enddocs %}

{% docs step1_months_to_completed_since_onboarding_created %}
Time difference in month between onboarding was initated and employee clicked activation link. Dimension required in cohort analysis.
{% enddocs %}

{% docs step1_hours_to_completed_since_previous_step %}
Time difference in hours between employee clicked activation link and previous step (onboarding initiated). Dimension required in cohort analysis.
{% enddocs %}

{% docs step1_days_to_completed_since_previous_step %}
Time difference in days between employee clicked activation link and previous step (onboarding initiated). Dimension required in cohort analysis.
{% enddocs %}

{% docs step1_weeks_to_completed_since_previous_step %}
Time difference in weeks between employee clicked activation link and previous step (onboarding initiated). Dimension required in cohort analysis.
{% enddocs %}

{% docs step1_months_to_completed_since_previous_step %}
Time difference in months between employee clicked activation link and previous step (onboarding initiated). Dimension required in cohort analysis.
{% enddocs %}

{% docs step2_has_additional_details_provided %}
Flag (T/F) - has employee provided EA additional details?
{% enddocs %}

{% docs step2_additional_details_provided_timestamp %}
Timestamp when employee provided EA additional details.
{% enddocs %}

{% docs step2_hours_to_completed_since_onboarding_created %}
Time difference in hours between employee provided EA additional details and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs step2_days_to_completed_since_onboarding_created %}
Time difference in days between employee provided EA additional details and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs step2_weeks_to_completed_since_onboarding_created %}
Time difference in weeks between employee provided EA additional details and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs step2_months_to_completed_since_onboarding_created %}
Time difference in months between employee provided EA additional details and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs step2_hours_to_completed_since_previous_step %}
Time difference in hours between employee provided EA additional details and employee clicked activation link. Dimension required in cohort analysis.
{% enddocs %}

{% docs step2_days_to_completed_since_previous_step %}
Time difference in days between employee provided EA additional details and employee clicked activation link. Dimension required in cohort analysis.
{% enddocs %}

{% docs step2_weeks_to_completed_since_previous_step %}
Time difference in weeks between employee provided EA additional details and employee clicked activation link. Dimension required in cohort analysis.
{% enddocs %}

{% docs step2_months_to_completed_since_previous_step %}
Time difference in months between employee provided EA additional details and employee clicked activation link. Dimension required in cohort analysis.
{% enddocs %}

{% docs step3_has_additional_details_approved %}
Flag (T/F) - are EA additional details approved by Deel?
{% enddocs %}

{% docs step3_additional_details_approved_timestamp %}
Timestamp when Deel approved EA additional details.
{% enddocs %}

{% docs step3_hours_to_completed_since_onboarding_created %}
Time difference in hours between EA additional details were approved and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs step3_days_to_completed_since_onboarding_created %}
Time difference in days between EA additional details were approved and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs step3_weeks_to_completed_since_onboarding_created %}
Time difference in weeks between EA additional details were approved and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs step3_months_to_completed_since_onboarding_created %}
Time difference in months between EA additional details were approved and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs step3_hours_to_completed_since_previous_step %}
Time difference in hours between EA additional details were approved and employee provided EA additional details. Dimension required in cohort analysis.
{% enddocs %}

{% docs step3_days_to_completed_since_previous_step %}
Time difference in days between EA additional details were approved and employee provided EA additional details. Dimension required in cohort analysis.
{% enddocs %}

{% docs step3_weeks_to_completed_since_previous_step %}
Time difference in weeks between EA additional details were approved and employee provided EA additional details. Dimension required in cohort analysis.
{% enddocs %}

{% docs step3_months_to_completed_since_previous_step %}
Time difference in months between EA additional details were approved and employee provided EA additional details. Dimension required in cohort analysis.
{% enddocs %}

{% docs step3b_has_compliance_docs_provided %}
Flag (T/F) - has employee provided compliance docs?
{% enddocs %}

{% docs step3c_has_work_eligibility_details_provided %}
Flag (T/F) - has employee provided work eligibility details?
{% enddocs %}

{% docs step3d_has_payroll_and_compliance_details_provided %}
Flag (T/F) - has employee provided payroll and compliance details?
{% enddocs %}

{% docs step4_is_employee_agreement_sent %}
Flag (T/F) - is employee agreement sent to employee?
{% enddocs %}

{% docs step4_employee_agreement_sent_timestamp %}
Timestamp when employee agreement (EA) was sent to employee.
{% enddocs %}

{% docs step4_hours_to_completed_since_onboarding_created %}
Time difference in hours between EA was sent and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs step4_days_to_completed_since_onboarding_created %}
Time difference in days between EA was sent and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs step4_weeks_to_completed_since_onboarding_created %}
Time difference in weeks between EA was sent and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs step4_months_to_completed_since_onboarding_created %}
Time difference in months between EA was sent and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs step4_hours_to_completed_since_previous_step %}
Time difference in hours between EA was sent and EA additional details were approved. Dimension required in cohort analysis.
{% enddocs %}

{% docs step4_days_to_completed_since_previous_step %}
Time difference in days between EA was sent and EA additional details were approved. Dimension required in cohort analysis.
{% enddocs %}

{% docs step4_weeks_to_completed_since_previous_step %}
Time difference in weeks between EA was sent and EA additional details were approved. Dimension required in cohort analysis.
{% enddocs %}

{% docs step4_months_to_completed_since_previous_step %}
Time difference in months between EA was sent and EA additional details were approved. Dimension required in cohort analysis.
{% enddocs %}

{% docs step5_is_employee_agreement_signed_by_employee %}
Flag (T/F) - is employee agreement signed by employee?
{% enddocs %}

{% docs step5_employee_agreement_signed_by_employee_timestamp %}
Timestamp when employee agreement was signed by employee.
{% enddocs %}

{% docs step5_hours_to_completed_since_onboarding_created %}
Time difference in hours between EA was signed by employee and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs step5_days_to_completed_since_onboarding_created %}
Time difference in days between EA was signed by employee and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs step5_weeks_to_completed_since_onboarding_created %}
Time difference in weeks between EA was signed by employee and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs step5_months_to_completed_since_onboarding_created %}
Time difference in months between EA was signed by employee and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs step5_hours_to_completed_since_previous_step %}
Time difference in hours between EA was signed by employee and EA was sent. Dimension required in cohort analysis.
{% enddocs %}

{% docs step5_days_to_completed_since_previous_step %}
Time difference in days between EA was signed by employee and EA was sent. Dimension required in cohort analysis.
{% enddocs %}

{% docs step5_weeks_to_completed_since_previous_step %}
Time difference in weeks between EA was signed by employee and EA was sent. Dimension required in cohort analysis.
{% enddocs %}

{% docs step5_months_to_completed_since_previous_step %}
Time difference in months between EA was signed by employee and EA was sent. Dimension required in cohort analysis.
{% enddocs %}

{% docs step6_is_employee_agreement_countersigned_by_deel %}
Flag (T/F) - is employee agreement countersigned by Deel?
{% enddocs %}

{% docs step6_employee_agreement_countersigned_by_deel_timestamp %}
Timestamp when employee agreement was countersigned by Deel.
{% enddocs %}

{% docs step6_hours_to_completed_since_onboarding_created %}
Time difference in hours between EA was countersigned by Deel and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs step6_days_to_completed_since_onboarding_created %}
Time difference in days between EA was countersigned by Deel and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs step6_weeks_to_completed_since_onboarding_created %}
Time difference in weeks between EA was countersigned by Deel and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs step6_months_to_completed_since_onboarding_created %}
Time difference in months between EA was countersigned by Deel and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs step6_hours_to_completed_since_previous_step %}
Time difference in hours between EA was countersigned by Deel and EA was signed by employee. Dimension required in cohort analysis.
{% enddocs %}

{% docs step6_days_to_completed_since_previous_step %}
Time difference in days between EA was countersigned by Deel and EA was signed by employee. Dimension required in cohort analysis.
{% enddocs %}

{% docs step6_weeks_to_completed_since_previous_step %}
Time difference in weeks between EA was countersigned by Deel and EA was signed by employee. Dimension required in cohort analysis.
{% enddocs %}

{% docs step6_months_to_completed_since_previous_step %}
Time difference in months between EA was countersigned by Deel and EA was signed by employee. Dimension required in cohort analysis.
{% enddocs %}

{% docs is_cancelled %}
Flag (T/F) - is onboarding cancelled?
{% enddocs %}

{% docs cancelled_timestamp %}
Timestamp when onboarding was cancelled.
{% enddocs %}

{% docs hours_to_cancelled_since_onboarding_created %}
Time difference in hours between onboarding was cancelled and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs days_to_cancelled_since_onboarding_created %}
Time difference in days between onboarding was cancelled and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs weeks_to_cancelled_since_onboarding_created %}
Time difference in weeks between onboarding was cancelled and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs months_to_cancelled_since_onboarding_created %}
Time difference in months between onboarding was cancelled and onboarding was initiated. Dimension required in cohort analysis.
{% enddocs %}

{% docs has_deposit_paid %}
Flag (T/F) - was deposit paid?
{% enddocs %}

{% docs has_bank_details_submitted %}
Flag (T/F) - were bank details provided?
{% enddocs %}

{% docs last_completed_funnel_step %}

What was the last completed funnel step (for completed, cancelled and onboardings still in progress)?

| Last completed funnel step                           |
|------------------------------------------------------|
| Step 0 - Activation link sent to employee            |
| Step 1 - Activation link clicked by employee         | 
| Step 2 - Additional details provided by employee     |
| Step 3 - Additional details approved by employee     |
| Step 4 - EA sent                                     |
| Step 5 - EA signed by employee                       |
| Step 6 - EA countersigned by Deel                    |

{% enddocs %}

{% docs cancellation_step %}

Funnel step on which employee onboarding got cancelled.

| Cancellation step                        |
|------------------------------------------|
| Step 1 - activation link not clicked     |
| Step 2 - EA additional details missing   | 
| Step 3 - EA not sent by HRX              |
| Step 4 - EA not sent                     |
| Step 5 - EA not signed by employee       |
| Step 6 - EA not countersigned by Deel    |
| Step 6 - EA countersigned by Deel        |

{% enddocs %}

{% docs was_any_deposit_collected %}
Flag (T/F) - was there any deposit paid (either accrual or standard)?
{% enddocs %}

{% docs accrual_deposit_amount_usd %}
Amount in USD of total accrual deposit paid.
{% enddocs %}

{% docs accrual_deposit_amount %}
Amount in local currency of total accrual deposit paid.
{% enddocs %}

{% docs accrual_deposit_amount_money_received %}
Amount in local currency of total accrual deposit paid for which money was received.
{% enddocs %}

{% docs accrual_deposit_amount_usd_money_received %}
Amount in USD of total accrual deposit paid for which money was received.
{% enddocs %}

{% docs count_accrual_deposit_installments_paid %}
How many installments of accrual deposit were paid?
{% enddocs %}

{% docs accrual_deposit_first_invoice_issued_at %}
Timestamp when first accrual deposit invoice was issued.
{% enddocs %}

{% docs accrual_deposit_first_invoice_paid_at %}
Timestamp when first accrual deposit invoice was paid.
{% enddocs %}

{% docs standard_deposit_amount_usd %}
Amount in USD of standard deposit paid.
{% enddocs %}

{% docs standard_deposit_amount %}
Amount in local currency of standard deposit paid.
{% enddocs %}

{% docs standard_deposit_amount_usd_money_received %}
Amount in USD of standard deposit paid for which money was received.
{% enddocs %}

{% docs standard_deposit_amount_money_received %}
Amount in local currency of standard deposit paid for which money was received.
{% enddocs %}

{% docs count_standard_deposit_invoices_paid %}
How many invoices with standard deposits were paid?
{% enddocs %}

{% docs standard_deposit_currency %}
Currency of a paid invoice of EOR_DEPOSIT type.
{% enddocs %}

{% docs standard_deposit_invoice_issued_at %}
Timestamp when standard deposit invoice was issued.
{% enddocs %}

{% docs standard_deposit_invoice_paid_at %}
Timestamp when standard deposit invoice was paid.
{% enddocs %}

{% docs standard_deposit_refund_amount_usd %}
Amount in USD of standard EOR deposit refund paid.
{% enddocs %}

{% docs standard_deposit_refund_amount %}
Amount in local currency of standard EOR deposit refund paid.
{% enddocs %}

{% docs count_standard_deposit_refund_invoices_paid %}
How many invoices with standard EOR deposit refund were paid?
{% enddocs %}

{% docs standard_deposit_refund_currency %}
Currency of a standard EOR deposit refund.
{% enddocs %}

{% docs standard_deposit_refund_invoice_issued_at %}
Timestamp when standard EOR deposit refund invoice was issued.
{% enddocs %}

{% docs standard_deposit_refund_invoice_paid_at %}
Timestamp when standard EOR deposit refund invoice was paid.
{% enddocs %}

{% docs accrual_and_severance_deposit_refund_amount_usd %}
Amount in USD of accrual & severance deposit refund paid.
{% enddocs %}

{% docs accrual_and_severance_deposit_refund_amount %}
Amount in local currency of accrual & severance deposit refund paid.
{% enddocs %}

{% docs count_accrual_and_severance_deposit_refund_invoices_paid %}
How many invoices with accrual & severance deposit refund were paid?
{% enddocs %}

{% docs accrual_and_severance_deposit_refund_currency %}
Currency of an accrual & severance deposit refund.
{% enddocs %}

{% docs accrual_and_severance_deposit_refund_invoice_issued_at %}
Timestamp when accrual & severance deposit refund invoice was issued.
{% enddocs %}

{% docs accrual_and_severance_deposit_refund_invoice_paid_at %}
Timestamp when accrual & severance deposit refund invoice was paid.
{% enddocs %}

{% docs expected_standard_deposit_currency %}
Currency of an invoice of EOR_DEPOSIT type that is currency open, processing or pending.
{% enddocs %}

{% docs expected_standard_deposit_amount_usd %}
Amount in USD of standard deposit expected to be paid - invoice on statuses: open, processing or pending.
{% enddocs %}

{% docs expected_standard_deposit_amount %}
Amount in local currency of standard deposit expected to be paid - invoice on statuses: open, processing or pending.
{% enddocs %}

{% docs expected_standard_deposit_invoice_issued_at %}
Timestamp when standard deposit invoice was issued - invoice on statuses: open, processing or pending.
{% enddocs %}

{% docs shield_deposit_currency %}
Currency of a shield deposit.
{% enddocs %}

{% docs shield_deposit_amount_usd %}
Amount in USD of shield deposit paid.
{% enddocs %}

{% docs shield_deposit_amount %}
Amount in local currency of shield deposit paid.
{% enddocs %}

{% docs count_shield_deposit_invoices_paid %}
How many invoices with shield deposit were paid?
{% enddocs %}

{% docs shield_deposit_first_invoice_issued_at %}
Timestamp when first shield deposit invoice was issued.
{% enddocs %}

{% docs shield_deposit_first_invoice_paid_at %}
Timestamp when first shield deposit invoice was paid.
{% enddocs %}

{% docs shield_deposit_refund_currency %}
Currency of a shield deposit refund.
{% enddocs %}

{% docs shield_deposit_refund_amount_usd %}
Amount in USD of shield deposit refund paid.
{% enddocs %}

{% docs shield_deposit_refund_amount %}
Amount in local currency of shield deposit refund paid.
{% enddocs %}

{% docs shield_deposit_refund_paid_at %}
Date when shield deposit invoice record was set to 'refunded'.
{% enddocs %}

{% docs severance_deposit_amount_usd %}
Amount in USD of severance deposit paid.
{% enddocs %}

{% docs severance_deposit_amount %}
Amount in local currency of severance deposit paid.
{% enddocs %}

{% docs count_severance_deposit_installments_paid %}
How many invoices with severance deposit were paid?
{% enddocs %}

{% docs severance_deposit_first_invoice_issued_at %}
Timestamp when first severance deposit invoice was issued.
{% enddocs %}

{% docs severance_deposit_first_invoice_paid_at %}
Timestamp when first severance deposit invoice was paid.
{% enddocs %}

{% docs standard_deposit_net_position_amount_usd %}
Net position of deposits [USD] - calculated as [standard deposit amount USD] - [standard deposit refund amount USD].
{% enddocs %}

{% docs shield_deposit_net_position_amount_usd %}
Net position of deposits [USD] - calculated as [shield deposit amount USD] - [shield deposit refund amount USD].
{% enddocs %}

{% docs total_deposit_net_position_amount_usd %}
Net position of deposits [USD] - calculated as [accrual deposit amount USD] + [severance deposit amount USD] + [standard deposit amount USD] - [standard deposit refund amount USD] - [accrual and severance deposit refund amount USD] + [shield deposit amount USD] - [shield deposit refund amount USD].
{% enddocs %}
