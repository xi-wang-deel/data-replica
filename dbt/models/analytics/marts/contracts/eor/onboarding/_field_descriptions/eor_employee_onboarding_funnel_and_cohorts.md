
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
