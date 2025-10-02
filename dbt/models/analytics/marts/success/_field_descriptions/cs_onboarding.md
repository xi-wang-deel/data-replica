# cs_onboarding

{% docs cs_onboarding__gp_journey %}
Journey type for GP success plans, depending on Opportunity Owner Segment, OBM Expected First Pay Cycle Quantity, Deel Entity Type, Success Plan Location, Count Parallel Runs and Days Created to Target GLD - defaults to null for non-GP success plans.
{% enddocs %}

{% docs cs_onboarding__current_notes_plain_text %}
Current values for notes plain text.
{% enddocs %}

{% docs cs_onboarding__current_onboarding_delay_reason %}
Current value for onboarding delay reason.
{% enddocs %}

{% docs cs_onboarding__current_onboarding_timeline_update_type %}
Current value for onboarding timeline update type.
{% enddocs %}

{% docs cs_onboarding__activated_contracts %}
Number of attributed contracts within the success plan scope (by product):
Number of attributed contracts within the success plan scope (by product):
* GP, PEO, USP: First Contract Cycle Date (default to First Revenue Date / Activated Date / Created Date) is on or before the first day of the month of Actual Go-Live Date (default to Current Expected Go-Live Date / OF Expected Go-Live Date) or Closed Date - whichever is greater - plus 4 months.
* Other: Start Date (default to First Contract Cycle Date / First Revenue Date) is between the first day of the month of Created Date and the first day of the month of Closed Date plus 4 months.
{% enddocs %}

{% docs cs_onboarding__activated_contracts_project_duration %}
Number of attributed contracts within the duration of the success plan (by product):
* GP, PEO, USP: First Contract Cycle Date (default to First Revenue Date / Activated Date / Created Date) is on the same month or before the month of Actual Go-Live Date or Closed Date - whichever is greater.
* Other: Start Date (default to First Contract Cycle Date / First Revenue Date) is between the first day of the month of Actual Go-Live Date or Closed Date - whichever is lesser - and the last day of the month of Actual Go-Live Date or Closed Date - whichever is greater.
{% enddocs %}

{% docs cs_onboarding__activated_contracts_first_cycle %}
Number of attributed contracts within the first cycle of the success plan (by product):
* GP, PEO, USP: First Contract Cycle Date (default to First Revenue Date / Activated Date / Created Date) is on or before the month of Actual Go-Live Date.
* Other: Start Date (default to First Contract Cycle Date / First Revenue Date) is within the month of Actual Go-Live Date.
{% enddocs %}

{% docs cs_onboarding__realized_mrr %}
Calculated field by product for the realized MRR. It is determined by multiplying the attributed contracts by the sales price.
{% enddocs %}

{% docs cs_onboarding__realized_mrr_project_duration %}
Calculated field by product for the realized MRR (project duration). It is determined by multiplying the attributed contracts (project duration) by the sales price.
{% enddocs %}

{% docs cs_onboarding__realized_mrr_first_cycle %}
Calculated field by product for the realized MRR (first cycle). It is determined by multiplying the activated contracts (first_cycle) by the sales price.
{% enddocs %}

{% docs cs_onboarding__days_onboarding_go_live %}
Number of days between Active Date and Actual Go-Live Date.
{% enddocs %}

{% docs cs_onboarding__days_onboarding_delay %}
Number of days between Delay Cutoff Date (based on Target Go-Live Date) and Actual Go-Live Date, for delayed success plans only.
{% enddocs %}

{% docs cs_onboarding__days_onboarding_delay_forecast %}
Predicted number of delayed days (based on Current Expected Go-Live Date being after Delay Cutoff Date).
{% enddocs %}

{% docs cs_onboarding__days_onboarding_delay_full %}
Number of days between Target Go-Live Date and Actual Go-Live Date, for delayed success plans only.
{% enddocs %}

{% docs cs_onboarding__is_included_in_delay_analysis %}
Flag determining whether the success plan should be included in any analysis regarding onboarding delays (based on Target Go-Live Date). Returns TRUE if the Delay Cutoff Date (Target) has already been reached, and if the Success Plan Type is in ('Core', 'COR', 'EOR', 'IC', 'PEO', 'Embedded Payroll', 'Managed USP').
{% enddocs %}

{% docs cs_onboarding__is_onboarding_completed %}
Returns TRUE if Actual Go-Live Date exists.
{% enddocs %}

{% docs cs_onboarding__is_completed_on_time %}
Boolean that determines whether a success plan was completed on time. The evaluation is based on the type of success plan (core, ic, eor, cor, peo, gp, or embedded payroll) and associated milestone dates. The key conditions are:
* Core, IC, EOR & COR, PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date is in the same or earlier month as Target Go-Live Date.
* HRIS, Deel Engage, Deel ATS, WFP, Compensation: Actual Go-Live Date is within 14 days of Target Go-Live Date.
{% enddocs %}

{% docs cs_onboarding__is_completed_on_time_excluding_delays %}
Boolean that determines whether a success plan was completed on time, excluding OBM preventable delays. If there is at least 1 JIRA ticket where is_delay_obm_preventable = 'Yes' associated with the organization, it defaults to TRUE. Otherwise, it follows the same logic as is_completed_on_time:
* Core, IC, EOR & COR, PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date is in the same or earlier month as Target Go-Live Date.
* HRIS, Deel Engage, Deel ATS, WFP, Compensation: Actual Go-Live Date is within 14 days of Target Go-Live Date.
{% enddocs %}

{% docs cs_onboarding__is_commitment_delivery %}
Boolean that determines whether a success plan counted towards the monthly commitment delivery. The evaluation is based on the type of success plan (core, ic, eor, cor, peo, gp, or embedded payroll) and associated milestone dates. The key conditions are:
* Core, IC, EOR & COR: Actual Go-Live Date is within 35 days of Current Expected Go-Live Date.
* PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date is in the same or earlier month as Current Expected Go-Live Date.
{% enddocs %}

{% docs cs_onboarding__is_commitment_delivery_excluding_delays %}
Boolean that determines whether a success plan counted towards the monthly commitment delivery, excluding OBM preventable delays. If there is at least 1 JIRA ticket where is_delay_obm_preventable = 'Yes' associated with the organization, it defaults to TRUE. Otherwise, it follows the same logic as is_commitment_delivery:
* Core, IC, EOR & COR: Actual Go-Live Date is within 35 days of Current Expected Go-Live Date.
* PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date is in the same or earlier month as Current Expected Go-Live Date.
{% enddocs %}

{% docs cs_onboarding__is_onboarding_delayed %}
Depends on the success plan type, and returns TRUE if:
* Core, IC, EOR & COR, PEO, GP, Embedded Payroll, Managed USP: Actual Go-Live Month (or Current Month, if it hasn't gone live yet) is later than Target Go-Live Month.
* HRIS, Deel Engage, Deel ATS, WFP, Compensation: Actual Go-Live Date (or Current Month, if it hasn't gone live yet) is 14 days or more later than Target Go-Live Date.
{% enddocs %}

{% docs cs_onboarding__is_client_delay %}
Flag indicating whether the success plan experienced any delays on the client's side.
{% enddocs %}

{% docs cs_onboarding__delay_cutoff_date_sales %}
This date represents the cutoff point from which a success plan is considered delayed (based on OF Expected Go-Live Date):
* Core, IC, EOR & COR, PEO, GP, Embedded Payroll, Managed USP: After OF Expected Go-Live Month.
{% enddocs %}

{% docs cs_onboarding__delay_cutoff_date_current %}
This date represents the cutoff point from which a success plan is considered delayed (based on Current Expected Go-Live Date):
* Core, IC, EOR & COR, PEO, GP, Embedded Payroll, Managed USP: After Current Expected Go-Live Month.
{% enddocs %}

{% docs cs_onboarding__delay_cutoff_date_target %}
This date represents the cutoff point from which a success plan is considered delayed (based on Target Go-Live Date):
* Core, IC, EOR & COR, PEO, GP, Embedded Payroll, Managed USP: After Target Go-Live Month.
* HRIS, Deel Engage, Deel ATS, WFP, Compensation: 14 days after Target Go-Live Date
{% enddocs %}

{% docs cs_onboarding__actual_go_live_date %}
True Go-live Date marked by product-specific indicators confirming client is live with intended scope:
* Core, IC, EOR & COR: Minimum Contract Attribution Date associated with the Success Plan.
* PEO: First PEO Regular Cycle Start Date.
* GP, Embedded Payroll, Managed USP: First Regular Approved Cycle Start Date.
* HRIS, Deel Engage, Deel ATS, WFP, Compensation: Closed Date.
{% enddocs %}

{% docs cs_onboarding__latest_onboarding_timeline_update_date %}
This date represents the last gainsight activity registered for a success plan.
{% enddocs %}